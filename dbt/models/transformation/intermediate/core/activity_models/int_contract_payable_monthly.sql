-- int_contract_payable_monthly

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
  )
}}

with dim_date as (
    select distinct date_trunc('month', date)::date as reporting_month
    from {{ ref('int_date') }}
    where date_trunc('month', date) <= date_trunc(month, current_date())
),

embedded_contracts as (
    select payroll_legal_entity_id
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where
        is_latest_payroll_setting = true
        and experience_type = 'GP'
        and has_embedded_payroll_enabled = true
    group by 1
),

base_invoices as (
    {{ dbt_utils.union_relations([ref('int_child_invoices'),ref('int_credit_notes')]) }} --noqa
),

invoice_atts as (
    select
        i.invoice_id,
        i.contract_id,
        i.parent_invoice_id,
        atts.transformed_contract_oid,
        atts.final_invoice_contract_type,
        i.status,
        i.type,
        i.issued_at,
        i.amount_usd
    from base_invoices as i
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
),

saas_fees as (
    select
        parent_invoice_id,
        transformed_contract_oid,
        min(issued_at) as min_issued
    from invoice_atts
    where
        contract_id = -208
        and status in ('processing', 'paid')
    group by 1, 2

),

contract_addons as (
    select
        contract_id,
        product_type,
        is_active
    from {{ ref('int_contract_addon_activation_dates') }}
    qualify row_number() over (partition by contract_id order by activated_at desc) = 1
),

contracts as (
    select
        c.*,
        org.organization_id,
        case
            when
                c.contract_type_main = 'ic' and addons.is_active and addons.product_type = 'premium' and addons.contract_id is not null
                then true
            when c.contract_type_main = 'ic' and addons.contract_id is null then false
            when c.contract_type_main != 'ic' and addons.contract_id is null then null
        end as ic_is_premium_active,
        shield_contracts.contract_id is not null as is_shielded
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on teams.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on c.contract_id = shield_contracts.contract_id
        left join contract_addons as addons
            on c.contract_id = addons.contract_id

),

payable_invoice_base as (
    select
        i.invoice_id,
        c.contract_id,
        c.organization_id,
        case
            when
                c.contract_type_main = 'gp'
                and embedded.payroll_legal_entity_id is not null then 'us_services'
            else coalesce(bucm.business_unit, 'no_business_unit_attributed')
        end as business_unit,
        case
            when bucm.primary_product_code is null then 'no_primary_product_attributed'
            when c.contract_type_main = 'ic' and c.is_shielded = true then 'cor'
            when
                c.contract_type_main = 'gp'
                and embedded.payroll_legal_entity_id is not null then 'usp'
            else bucm.primary_product_code
        end as primary_product_code,
        case
            when c.contract_type_main = 'ic' then least(i.issued_at, sf.min_issued)
            else i.issued_at
        end as issued_at,
        coalesce(
            date_trunc('month', first_value(i.issued_at) over (partition by i.contract_id order by i.issued_at)) = date_trunc('month', i.issued_at),
            false
        )
            as is_new_contract,
        case
            when c.contract_type = 'gp_client_agreement' then 'gp'
            else c.contract_type_main
        end as contract_type,
        c.is_shielded,
        c.ic_is_premium_active,
        round(i.amount_usd, 2) as amount_usd,
        date_trunc(month, i.issued_at) as issued_month,
        case
            --request made by business controls to keep the payable status aligned with how we recognize revenue from those streams
            --gp payables are only populated by gp_client_agreement contracts, which means only legal entities are payable and not individual employees
            when c.contract_type_main = 'ic' and i.status in ('processing', 'paid') then true
            when c.contract_type_main = 'eor' and i.status in ('pending', 'preprocessing', 'processing', 'paid', 'open') then true
            when c.contract_type_main = 'gp' and i.status in ('pending', 'preprocessing', 'processing', 'paid') then true
            when c.contract_type = 'gp_client_agreement' and i.status in ('pending', 'preprocessing', 'processing', 'paid') then true
            else false
        end as is_rev_recognition_aligned
    from invoice_atts as i
        left join contracts as c
            on c.contract_id = i.contract_id
        left join {{ ref('business_unit_contract_mapping') }} as bucm
            on i.final_invoice_contract_type = bucm.contract_type
        left join saas_fees as sf
            on
                i.parent_invoice_id = sf.parent_invoice_id
                and c.contract_oid = sf.transformed_contract_oid
        left join embedded_contracts as embedded on c.client_legal_entity_id = embedded.payroll_legal_entity_id
    where
        true
        and i.type not in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'REFUND_STATEMENT', 'CREDIT_NOTE', 'CREDIT_STATEMENT')
        and i.issued_at is not null
        and c.contract_id > 0
        and date_trunc(month, i.issued_at) <= date_trunc(month, current_date)
        and is_rev_recognition_aligned = true

),

payable_aggregation as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'issued_month', 'organization_id', 'primary_product_code']) }} as unique_key,
        issued_month as reporting_month,
        contract_id,
        organization_id,
        business_unit,
        primary_product_code,
        contract_type,
        is_new_contract,
        is_shielded,
        ic_is_premium_active,
        count(distinct invoice_id) as invoices_payable,
        round(sum(amount_usd), 2) as amount_usd_payable
    from payable_invoice_base
    group by all
),

payable_contract_ranges as (
    select
        contract_id,
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_month)::date as min_payable_month,
        max(reporting_month)::date as max_payable_month,
        -- deactivation occurs in the month after the max_payable_month
        -- this allows for counting payables in the current month, while excluding deactivations until after the month is completed
        case
            when max_payable_month >= dateadd(month, -1, date_trunc(month, current_date)) then max_payable_month
            else dateadd(month, 1, max_payable_month)
        end as adj_max_payable_month
    from payable_aggregation
    where invoices_payable > 0
    group by all
),

payable_contract_date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['p.contract_id', 'd.reporting_month', 'p.organization_id', 'p.primary_product_code']) }} as unique_key,
        d.reporting_month,
        p.contract_id,
        p.organization_id,
        p.business_unit,
        p.primary_product_code
    from dim_date as d
        left join payable_contract_ranges as p
            on d.reporting_month between p.min_payable_month and p.adj_max_payable_month
),

final as (
    select
        spine.unique_key,
        spine.reporting_month,
        spine.contract_id,
        spine.organization_id,
        spine.business_unit,
        spine.primary_product_code,
        agg.contract_type,
        coalesce(agg.contract_id, false) as is_payable,
        -- lag to bring the previous month status regarding if it's payable
        coalesce(lag(is_payable, 1) over (partition by spine.contract_id order by spine.reporting_month asc), false)
            as previous_payable_cont,
        -- if contract is payable on month & not in previous, will classify contract activated payable for actual month
        coalesce(
            previous_payable_cont = false
            and is_payable = true, false
        ) as is_payable_activated,
        coalesce(
            previous_payable_cont = true
            and is_payable = false, false
        ) as is_payable_deactivated,
        agg.is_new_contract,
        agg.is_shielded,
        agg.ic_is_premium_active,
        agg.invoices_payable,
        agg.amount_usd_payable
    from payable_contract_date_spine as spine
        left join payable_aggregation as agg
            on
                spine.contract_id = agg.contract_id
                and spine.reporting_month = agg.reporting_month
)

select *
from final
