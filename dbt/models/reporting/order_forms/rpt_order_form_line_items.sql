-- rpt_order_form_line_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with
dim_organization as (select * from {{ ref('dim_organization') }}),

prepaid_billing_client_contracts as (
    select * from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
    where
        organization_id is not null
        and status in ('ACTIVE', 'NOT_STARTED', 'COMPLETED')
),

terminated_prepaid_billing_client_contracts as (
    select * from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
    where
        organization_id is not null
        and status = 'TERMINATED'
),

prepaid_billing_order_cost as (
    select * from {{ ref('stg_deel_public__prepaid_billing_order_cost') }}
),

salesforce_opportunity as (
    select *
    from {{ ref('salesforce_opportunities') }}
),

salesforce_opportunity_line_item as (
    select * from {{ ref('stg_salesforce_deel__opportunity_line_items') }}

),

salesforce_product2 as (
    select * from {{ ref('stg_salesforce_deel__product_info') }}
),

product_mapping as (
    select * from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

salesforce_account as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

salesforce_user as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

admin_order_form_mapping as (
    select * from {{ ref('admin_order_form_mapping') }}
),

stg_salesforce_deel__opportunities_daily as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities_daily') }}
),

sfdc_sign_date as ( -- Gets the signature date - Uses daily snapshots for fallback
    select
        od.id as opportunity_id,
        coalesce(min(so.order_form_signed_date), min(od.partition_date)) as signed_at
    from stg_salesforce_deel__opportunities_daily as od
        left join salesforce_opportunity as so
            on od.id = so.opportunity_id
    where od.deal_room_status_c = 'WON'
    group by 1
),

superseded_opp_ids as (
    select distinct
        trim(s.value) as superseded_opportunity_id,
        true as is_superseded
    from prepaid_billing_client_contracts as c,
        lateral flatten(input => split(c.superseding_sync_reference, ',')) as s
    where
        c.is_superseding
        and c.sync_reference != superseded_opportunity_id
        and superseded_opportunity_id != ''
),


/*=============================================ADMIN SOURCE============================================*/
admin_prepaid_contracts as ( -- Retrieves prepaid contracts from admin not found in SFDC
    select
        cc.organization_id,
        do.name as organization_name,
        cc.prepaid_billing_client_contract_id::varchar as prepaid_contract_id,
        cc.client_billing_entity_id,
        cc.sync_reference as opportunity_id,
        cc.start_date::date as contract_start_date,
        cc.end_date::date as contract_end_date,
        cc.created_at as signed_at,

        -- summation logic matches Order cost section in Admin
        cc.prepaid_amount_total + cc.amount_granted + cc.loyalty_credits + cc.partner_credits as total_order_cost,
        nullif(oc.cost_amount_eor::number, 0) as eor,
        nullif(oc.cost_amount_contractor::number + oc.cost_amount_premium::number, 0) as ic,
        nullif(oc.cost_amount_shield::number, 0) as shd,
        nullif(oc.cost_amount_peo::number, 0) as peo,
        nullif(oc.cost_amount_us_payroll::number, 0) as usp,
        nullif(oc.cost_amount_global_payroll::number, 0) as gp,
        nullif(oc.cost_amount_other::number, 0) as other,
        nullif(
            (
                total_order_cost
                - coalesce(eor, 0)
                - coalesce(ic, 0)
                - coalesce(shd, 0)
                - coalesce(peo, 0)
                - coalesce(usp, 0)
                - coalesce(gp, 0)
                - coalesce(other, 0)
            )::number,
            0
        ) as missing_product,

        count(prepaid_contract_id) over (partition by opportunity_id) as count_opportunity_id_used

    from prepaid_billing_client_contracts as cc
        left join prepaid_billing_order_cost as oc
            on
                cc.prepaid_billing_client_contract_id = oc.prepaid_billing_client_contract_id
        left join dim_organization as do
            on cc.organization_id = do.organization_id
),

admin_contracts_unpivot as ( -- Unpivot admin products
    select
        'admin' as source,
        lower(primary_product_code) as primary_product_code,
        case
            when opportunity_id in (select opportunity_id from salesforce_opportunity where quote_id is null) then 'Synced'
            when primary_product_code = 'missing_product' then 'Admin only - no products'
            else 'Admin only'
        end as sync_status,
        organization_id,
        organization_name,
        prepaid_contract_id,
        client_billing_entity_id,
        opportunity_id,

        -- used to allocate SF SKUs when multiple order forms use the same opportunity
        case
            -- no opportunity results in 100% percentage
            when opportunity_id is null then total_amount
            else sum(total_amount) over (partition by opportunity_id, primary_product_code)
        end as opportunity_primary_product_total_amount,

        total_amount / opportunity_primary_product_total_amount as primary_product_percentage,

        contract_start_date,
        contract_end_date,
        signed_at,
        ceil(datediff('month', contract_start_date, contract_end_date) / 12) as contract_length_years,

        contract_start_date as of_product_start_date,
        contract_end_date as of_product_end_date,
        -- iff(primary_product_code = 'OTHER', contract_start_date, contract_end_date) as of_product_end_date, -- other products are assumed to be one-time
        greatest(datediff('month', of_product_start_date, of_product_end_date), 1) as of_product_duration_months, -- 1 month minimum duration for one-time products'
        ceil(of_product_duration_months / 12) as of_product_duration_years, -- 1 year minimum duration
        of_product_duration_months > 1 as is_recurring, --assumes all products longer than 1 month are recurring
        case
            when is_recurring = true then 'primary_recurring'
            else 'one-time'
        end as quantity_type, -- not relevant for admin

        total_amount,
        total_amount / of_product_duration_months as monthly_amount

    from admin_prepaid_contracts
    -- these primary_product_codes are actually admin categories, but differ slightly.
        -- for simplicity they are treated as the same thing.
        unpivot (total_amount for primary_product_code in (eor, ic, shd, peo, usp, gp, other, missing_product))
),

years as (
    -- generates rows from 1 to 50
    select row_number() over (order by seq4()) as year
    from table(generator(rowcount => 50))
),

admin_contracts_yearly as (
    select
        a.source,
        a.sync_status,
        a.organization_id,
        a.organization_name,
        a.prepaid_contract_id,
        a.client_billing_entity_id,
        a.opportunity_id,
        a.signed_at,
        concat(a.source, '-', a.prepaid_contract_id, '-', a.primary_product_code, '-year-', y.year) as line_item_id,
        dateadd(year, y.year - 1, a.of_product_start_date) as product_start_date,
        least(a.of_product_end_date, product_start_date + interval '1 year' - interval '1 day') as product_end_date,
        y.year as product_year,
        max(a.of_product_duration_years) over (partition by a.prepaid_contract_id) as order_form_duration_years,
        datediff('month', product_start_date, product_end_date + interval '1 day') as product_duration_months,
        a.is_recurring,
        a.quantity_type,
        a.primary_product_code,
        product_duration_months * a.monthly_amount as total_amount

    from admin_contracts_unpivot as a
        left join years as y on a.of_product_duration_years >= y.year
),

admin_of_line_items as (
    select
        acy.source,
        acy.sync_status,
        acy.organization_id,
        acy.organization_name,
        do.account_id,
        account_owner.name as account_owner_name,
        account_owner.region as account_owner_region,
        account_owner.sub_region as account_owner_sub_region,
        account_owner.segment as account_owner_segment,
        acy.prepaid_contract_id,
        acy.client_billing_entity_id,
        acy.opportunity_id,
        acy.line_item_id,
        null as quote_id,
        null as product_code,
        null as product_name,
        null as country_name,
        acy.signed_at,
        acy.product_start_date,
        acy.product_end_date,
        acy.product_year,
        acy.order_form_duration_years,
        acy.product_duration_months,
        acy.is_recurring,
        acy.quantity_type,
        null as first_invoice_date,
        null as list_price,
        null as net_price,
        null as quantity,
        acy.primary_product_code,
        acy.total_amount

    from admin_contracts_yearly as acy
        left join dim_organization as do
            on acy.organization_id = do.organization_id
        left join salesforce_account as a
            on do.account_id = a.account_id
        left join salesforce_user as account_owner
            on a.account_owner_id = account_owner.user_id
),

admin_prepaid_contracts_grouped as (
    -- singular date fields by opportunity_id, used as fallback values
    select
        opportunity_id,
        min(signed_at)::timestamp as first_signed_at
    from admin_prepaid_contracts
    group by all
),

/*=============================================SFDC SOURCE============================================*/

sfdc_recurring_products as (
    -- per Nico I., line items with the "year" field set are recurring
    -- pre-CPQ deals would not have this, so this CTE produces the list of product codes that are recurring
    -- primary_recurring is a concept by data team
    select distinct
        oli.product_code,
        oli.product_code in (
            'EOR',
            'IC', 'IC-P', 'DCP', 'DCE',
            'SHD', 'SHD-A',
            'PEO-T1', 'PEO-T2',
            'USP',
            'GP',
            'MOB-EOR',
            'DHR',
            'ENG'
        ) as is_primary_recurring
    from salesforce_opportunity_line_item as oli
        left join salesforce_opportunity as o
            on oli.opportunity_id = o.opportunity_id
    where
        -- o.deal_type = 'Committed' -- excluded due to synced OFs to non-Committed deal_type
        o.deal_room_status = 'WON'
        and oli.order_form_year rlike 'Year \\d'
),

sfdc_of_line_items as (
    select
        'salesforce' as source,
        case
            when cc.opportunity_id is not null then 'Synced'
            else 'Salesforce only'
        end as sync_status,
        case
            when cc.opportunity_id is not null then do.organization_id
            else a.organization_id::int
        end as organization_id,
        case
            when cc.opportunity_id is not null then do.name
            else ado.name
        end as organization_name,
        a.account_owner_id,
        account_owner.name as account_owner_name,
        account_owner.region as account_owner_region,
        account_owner.sub_region as account_owner_sub_region,
        account_owner.segment as account_owner_segment,
        cc.prepaid_contract_id,
        cc.client_billing_entity_id,
        oli.opportunity_id,
        oli.line_item_id,
        o.quote_id,
        oli.product_code,
        p2.product_name,
        oli.line_item_country_name as country_name,
        coalesce(sd.signed_at, ccg.first_signed_at) as signed_at,
        oli.order_form_start_date as product_start_date,
        oli.order_form_end_date as product_end_date,
        coalesce(regexp_replace(oli.order_form_year, '[^0-9]'), 1)::int as product_year, -- Assumes year 1 when year not assigned as product_year,
        (max(product_year) over (partition by oli.opportunity_id))::int as order_form_duration_years,
        case
            when oli.product_code = 'GP End of the Year Report' then 1
            -- sometimes PEO will have a duration of 1 because it is a fixed price model in Dealhub
            when
                oli.product_code rlike 'PEO-T\\d'
                then greatest_ignore_nulls(oli.order_form_duration, datediff(month, product_start_date, product_end_date + interval '1 day'), 1)
            else
                coalesce(
                    oli.order_form_duration,
                    greatest_ignore_nulls(datediff(month, product_start_date, product_end_date + interval '1 day'), 1) -- Assumes minimum 1 month
                )
        end as product_duration_months,

        rp.product_code is not null as is_recurring,
        case
            when rp.is_primary_recurring = true then 'primary_recurring'
            when rp.product_code is not null then 'secondary_recurring'
            else 'one-time'
        end as quantity_type,
        oli.first_invoice_date as first_invoice_date,
        oli.line_item_list_price as list_price,
        oli.net_price,

        coalesce(cc.count_opportunity_id_used, 1) as count_opportunity_id_used_min_1,
        ccli.primary_product_percentage,

        /*
        case 1: if only one admin OF is synced with this opportunity -> don't split
        case 2: if we have a percent to allocate this primary product -> use it
        case 3: if we search the entire opportunity_id and this primary product has no allocation for any admin order form
                    -> naive equal split by the number of admin order forms
        else: 0 (another order form uses this product)
         */
        case
            when count_opportunity_id_used_min_1 = 1
                then oli.line_item_quantity
            when ccli.primary_product_percentage is not null
                then oli.line_item_quantity * ccli.primary_product_percentage
            when
                sum(coalesce(ccli.primary_product_percentage, 0)) over (partition by cc.opportunity_id, coalesce(p.primary_product_code, 'other')) = 0
                then oli.line_item_quantity / count_opportunity_id_used_min_1
            else 0
        end as quantity,

        coalesce(p.primary_product_code, 'other') as primary_product_code,

        case
            when count_opportunity_id_used_min_1 = 1
                then oli.total_price
            when ccli.primary_product_percentage is not null
                then oli.total_price * ccli.primary_product_percentage
            when
                sum(coalesce(ccli.primary_product_percentage, 0)) over (partition by cc.opportunity_id, coalesce(p.primary_product_code, 'other')) = 0
                then oli.total_price / count_opportunity_id_used_min_1
            else 0
        end as total_amount

    from salesforce_opportunity_line_item as oli
        left join salesforce_opportunity as o
            on oli.opportunity_id = o.opportunity_id
        left join product_mapping as p
            on oli.product_code = p.domain_product_name
        left join salesforce_product2 as p2
            on oli.product_id = p2.product_name_id
        left join sfdc_recurring_products as rp
            on oli.product_code = rp.product_code
        left join salesforce_account as a
            on o.account_id = a.account_id
        left join dim_organization as ado
            on a.organization_id = ado.organization_id
        left join admin_prepaid_contracts as cc
            on oli.opportunity_id = cc.opportunity_id
        left join admin_prepaid_contracts_grouped as ccg
            on oli.opportunity_id = ccg.opportunity_id
        left join admin_order_form_mapping as ofm
            on oli.product_code = ofm.salesforce_product_code
        left join admin_contracts_unpivot as ccli
            on
                cc.prepaid_contract_id = ccli.prepaid_contract_id
                and ofm.primary_product_code = ccli.primary_product_code
        left join dim_organization as do
            on cc.organization_id = do.organization_id
        left join salesforce_user as account_owner
            on a.account_owner_id = account_owner.user_id
        left join sfdc_sign_date as sd
            on oli.opportunity_id = sd.opportunity_id

    where
        -- either the opp is already getting synced,
        -- or the opp has as a Committed Deal Type and has a WON DealRoom Status and is not Closed Lost
        (
            cc.opportunity_id is not null
            or (
                o.deal_type = 'Committed'
                and o.deal_room_status = 'WON'
                and o.stage_name != 'Closed Lost'
            )
        )
        -- exclude superseded
        and not exists (select 1 from superseded_opp_ids as s where s.superseded_opportunity_id = oli.opportunity_id)
        -- exclude if salesforce only (unsynced) and it would have matched a terminated admin contract
        -- TODO: revisit this exclusion
        and iff(
            cc.opportunity_id is not null, -- synced
            true,
            not exists (select 1 from terminated_prepaid_billing_client_contracts as t where t.sync_reference = oli.opportunity_id)
        )
),

union_sources as (
    select * exclude (count_opportunity_id_used_min_1, primary_product_percentage) from sfdc_of_line_items
    union
    -- avoid double counting: exclude admin contracts if it's already synced,
    -- and exclude if the org has a Salesforce-only OFs
    -- and exclude synced line items
    -- and exclude superseded order forms
    select * from admin_of_line_items as a
    where
        not exists (select 1 from sfdc_of_line_items as s where s.prepaid_contract_id = a.prepaid_contract_id)
        and not exists (select 1 from sfdc_of_line_items as s where s.sync_status = 'Salesforce only' and s.organization_id = a.organization_id)
        and a.sync_status != 'Synced'
        and not exists (select 1 from superseded_opp_ids as s where s.superseded_opportunity_id = a.opportunity_id)
),

/*=============================================CALCULATE METRICS============================================*/
final as (
    select
        * exclude (total_amount, quantity),

        {{ dbt_utils.generate_surrogate_key(['prepaid_contract_id', 'line_item_id']) }} as unique_key,

        quantity as committed_quantity,

        case
            when product_code = 'GP End of the Year Report' then date_from_parts(year(product_start_date), 12, 1)
            else date_trunc(month, coalesce(product_start_date, first_invoice_date))
        end as committed_revenue_start_month,

        case -- revenue is included in this final month
            when product_code = 'GP End of the Year Report' then committed_revenue_start_month
            when product_end_date is null then committed_revenue_start_month
            else date_trunc(month, dateadd(month, product_duration_months, product_start_date)) - interval '1 month'
        end as committed_revenue_end_month,

        date_trunc(month, current_date()) between committed_revenue_start_month and committed_revenue_end_month as is_committed_revenue_now,

        iff(is_recurring, div0(total_amount, product_duration_months), 0) as committed_monthly_recurring_revenue,
        committed_monthly_recurring_revenue * 12 as committed_annual_recurring_revenue,
        iff(is_recurring, total_amount, 0) as committed_recurring_revenue,
        iff(is_recurring, 0, total_amount) as committed_one_time_revenue,
        total_amount as committed_revenue,
        case when quantity_type = 'primary_recurring' then quantity end as committed_primary_recurring_quantity,

        -- for ease of querying
        case when product_year = 1 then committed_monthly_recurring_revenue end as year_1_committed_monthly_recurring_revenue,
        case when product_year = 1 then committed_annual_recurring_revenue end as year_1_committed_annual_recurring_revenue,
        case when product_year = 1 then committed_recurring_revenue end as year_1_committed_recurring_revenue,
        case when product_year = 1 then committed_one_time_revenue end as year_1_committed_one_time_revenue,
        case when product_year = 1 then committed_revenue end as year_1_committed_revenue,
        case when product_year = 1 then committed_quantity end as year_1_committed_quantity,
        case when product_year = 1 then committed_primary_recurring_quantity end as year_1_committed_primary_recurring_quantity

    from union_sources
    where {{ filter_out_test_org_id('organization_id') }}
)

select *
from final
