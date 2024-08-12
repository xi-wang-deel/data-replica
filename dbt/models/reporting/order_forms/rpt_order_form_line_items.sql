-- rpt_order_form_line_items

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    tags = ['hourly']
) }}

with
dim_organization as (select * from {{ ref('dim_organization') }}),

prepaid_billing_client_contracts as (
    select * from {{ source('deel_public', 'prepaid_billing_client_contracts') }}
    where
        organization_id is not null
        and status in ('ACTIVE', 'NOT_STARTED', 'COMPLETED')
        and not _fivetran_deleted
),

prepaid_billing_order_cost as (
    select * from {{ source('deel_public', 'prepaid_billing_order_cost') }}
    where not _fivetran_deleted
),

salesforce_opportunity as (
    select * from {{ source('salesforce', 'opportunity') }}
    where not is_deleted and not _fivetran_deleted
),

salesforce_opportunity_line_item as (
    select * from {{ source('salesforce', 'opportunity_line_item') }}
    where not is_deleted and not _fivetran_deleted
),

salesforce_product2 as (
    select * from {{ ref('stg_salesforce_deel__product_info') }}
),

product_mapping as (
    select * from {{ ref('business_units_product_code_mapping') }}
),

salesforce_account as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

salesforce_user as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

prepaid_billing_client_contracts_dedupe as (
    -- select one Admin OF per sync_reference
    -- arbitrary but select first ID based on start_date
    select
        *,
        listagg(id::varchar, ',') within group (order by start_date asc) over (partition by sync_reference) as list_prepaid_contract_ids,
        row_number() over (partition by sync_reference order by start_date asc) as row_num
    from prepaid_billing_client_contracts
    qualify row_num = 1
),

/*=============================================SFDC SOURCE============================================*/
sfdc_of_line_items as (
    select
        'salesforce' as source,
        case
            when cc.sync_reference is not null then 'Synced'
            else 'Salesforce only'
        end as sync_status,
        coalesce(do.organization_id, a.organization_id) as organization_id,
        coalesce(do.name, a.account_name) as organization_name,
        a.account_owner_id,
        account_owner.name as account_owner_name,
        account_owner.region as account_owner_region,
        account_owner.sub_region as account_owner_sub_region,
        account_owner.segment as account_owner_segment,
        cc.id::varchar as prepaid_contract_id,
        cc.list_prepaid_contract_ids,
        cc.client_billing_entity_id,
        oli.opportunity_id,
        oli.id as line_item_id,
        oli.product_code,
        p2.product_name,
        oli.start_date_c as product_start_date,
        oli.end_date_c as product_end_date,
        coalesce(regexp_replace(oli.year_c, '[^0-9]'), 1)::int as product_year, -- Assumes year 1 when year not assigned as product_year,
        (max(product_year) over (partition by oli.opportunity_id))::int as order_form_duration_years,
        oli.dealhub_duration_c as product_duration_months,
        coalesce(datediff(month, product_start_date, product_end_date + interval '1 day'), 1) as calculated_product_duration_months,
        oli.first_invoice_date_c as first_invoice_date,
        oli.list_price_cpq_c as list_price,
        oli.net_price_per_unit_for_consumption_c as net_price,
        oli.dealhub_quantity_c as quantity,
        coalesce(p.primary_product_code, 'other') as primary_product_code,
        oli.total_price as total_amount

    from salesforce_opportunity_line_item as oli
        left join salesforce_opportunity as o
            on oli.opportunity_id = o.id
        left join product_mapping as p
            on oli.product_code = p.domain_product_name
        left join salesforce_product2 as p2
            on oli.product_2_id = p2.product_name_id
        left join salesforce_account as a
            on o.account_id = a.account_id
        left join prepaid_billing_client_contracts_dedupe as cc
            on oli.opportunity_id = cc.sync_reference
        left join dim_organization as do
            on cc.organization_id = do.organization_id
        left join salesforce_user as account_owner
            on a.account_owner_id = account_owner.user_id

    where
        -- either the opp is already getting synced, or we have a closed won opp for an org with no OFs
        -- this is to reduce double-counting unsynced OFs
        cc.sync_reference is not null
        or (
            o.deal_type_c = 'Committed'
            and o.stage_name = 'Closed Won'
            and a.organization_id not in (select organization_id from prepaid_billing_client_contracts)
        )
),

/*=============================================ADMIN SOURCE============================================*/
admin_prepaid_contracts as ( -- Retrieves prepaid contracts from admin not found in SFDC
    select
        cc.organization_id,
        do.name as organization_name,
        cc.id::varchar as prepaid_contract_id,
        cc.client_billing_entity_id,
        cc.sync_reference as opportunity_id,
        cc.start_date::date as contract_start_date,
        cc.end_date::date as contract_end_date,

        cc.prepaid_amount_total::number as prepaid_amount_total,
        nullif(oc.cost_amount_eor::number, 0) as eor,
        nullif(oc.cost_amount_contractor::number + oc.cost_amount_premium::number, 0) as ic,
        nullif(oc.cost_amount_shield::number, 0) as shd,
        nullif(oc.cost_amount_peo::number, 0) as peo,
        nullif(oc.cost_amount_us_payroll::number, 0) as usp,
        nullif(oc.cost_amount_global_payroll::number, 0) as gp,
        nullif(oc.cost_amount_other::number, 0) as other,
        nullif(
            (
                cc.prepaid_amount_total::number
                - coalesce(eor, 0)
                - coalesce(ic, 0)
                - coalesce(shd, 0)
                - coalesce(peo, 0)
                - coalesce(usp, 0)
                - coalesce(gp, 0)
                - coalesce(other, 0)
            )::number,
            0
        ) as missing_product

    from prepaid_billing_client_contracts as cc
        left join prepaid_billing_order_cost as oc
            on
                cc.id = oc.prepaid_billing_client_contract_id
                and not oc._fivetran_deleted
        left join dim_organization as do
            on cc.organization_id = do.organization_id
    where
        not cc._fivetran_deleted
        and cc.id::varchar not in (select distinct prepaid_contract_id from sfdc_of_line_items where prepaid_contract_id is not null)
),

admin_contracts_unpivot as ( -- Unpivot admin products
    select
        'admin' as source,
        case
            when primary_product = 'MISSING_PRODUCT' then 'Admin only - no products'
            else 'Admin only'
        end as sync_status,
        organization_id,
        organization_name,
        prepaid_contract_id,
        client_billing_entity_id,
        opportunity_id,
        primary_product,

        contract_start_date,
        contract_end_date,
        ceil(datediff('month', contract_start_date, contract_end_date) / 12) as contract_length_years,

        contract_start_date as of_product_start_date,
        contract_end_date as of_product_end_date,
        -- iff(primary_product = 'OTHER', contract_start_date, contract_end_date) as of_product_end_date, -- other products are assumed to be one-time
        greatest(datediff('month', of_product_start_date, of_product_end_date), 1) as of_product_duration_months, -- 1 month minimum duration for one-time products'
        ceil(of_product_duration_months / 12) as of_product_duration_years, -- 1 year minimum duration

        total_amount,
        total_amount / of_product_duration_months as monthly_amount

    from admin_prepaid_contracts
        unpivot (total_amount for primary_product in (eor, ic, shd, peo, usp, gp, other, missing_product))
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
        concat(a.source, '-', a.prepaid_contract_id, '-', lower(a.primary_product), '-year-', y.year) as line_item_id,
        dateadd(year, y.year - 1, a.of_product_start_date) as product_start_date,
        least(a.of_product_end_date, product_start_date + interval '1 year' - interval '1 day') as product_end_date,
        y.year as product_year,
        max(a.of_product_duration_years) over (partition by a.prepaid_contract_id) as order_form_duration_years,
        datediff('month', product_start_date, product_end_date + interval '1 day') as product_duration_months,
        product_duration_months as calculated_product_duration_months,
        lower(a.primary_product) as primary_product_code,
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
        acy.prepaid_contract_id as list_prepaid_contract_ids,
        acy.client_billing_entity_id,
        acy.opportunity_id,
        acy.line_item_id,
        null as product_code,
        null as product_name,
        acy.product_start_date,
        acy.product_end_date,
        acy.product_year,
        acy.order_form_duration_years,
        acy.product_duration_months,
        acy.calculated_product_duration_months,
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

union_sources as (
    select * from sfdc_of_line_items
    union
    select * from admin_of_line_items
),

/*=============================================CALCULATE METRICS============================================*/
final as (
    select
        * exclude (total_amount, quantity),

        prepaid_contract_id::varchar != list_prepaid_contract_ids as has_multiple_prepaid_contract_ids,

        quantity as expected_quantity,

        case
            when product_code = 'GP End of the Year Report' then date_from_parts(year(product_start_date), 12, 1)
            else date_trunc(month, coalesce(product_start_date, first_invoice_date))
        end as expected_revenue_start_month,

        case -- revenue is included in this final month
            when product_code = 'GP End of the Year Report' then expected_revenue_start_month
            when product_end_date is null then expected_revenue_start_month
            else date_trunc(month, dateadd(month, product_duration_months, product_start_date)) - interval '1 month'
        end as expected_revenue_end_month,

        date_trunc(month, current_date()) between expected_revenue_start_month and expected_revenue_end_month as is_expected_revenue_now,

        calculated_product_duration_months > 1 as is_recurring,
        iff(is_recurring, total_amount / product_duration_months, 0) as expected_monthly_recurring_revenue,
        iff(is_recurring, total_amount, 0) as expected_recurring_revenue,
        iff(is_recurring, 0, total_amount) as expected_one_time_revenue,
        total_amount as expected_revenue,

        case
            when product_code in (
                'EOR',
                'IC', 'IC-P',
                'SHD', 'SHD-A',
                'PEO-T1', 'PEO-T2',
                'USP',
                'GP',
                'MOB-EOR', 'MOB-SA',
                'DHR',
                'ENG'
            ) then 'primary_recurring'
            when source = 'admin' and primary_product_code not in ('other') then 'primary_recurring'
            when is_recurring then 'secondary_recurring'
            else 'one-time'
        end as quantity_type,
        case when quantity_type = 'primary_recurring' then quantity end as expected_primary_recurring_quantity,

        -- for ease of querying
        case when product_year = 1 then expected_monthly_recurring_revenue end as year_1_expected_monthly_recurring_revenue,
        case when product_year = 1 then expected_recurring_revenue end as year_1_expected_recurring_revenue,
        case when product_year = 1 then expected_one_time_revenue end as year_1_expected_one_time_revenue,
        case when product_year = 1 then expected_revenue end as year_1_expected_revenue,
        case when product_year = 1 then expected_primary_recurring_quantity end as year_1_expected_primary_recurring_quantity,

        case when product_year = order_form_duration_years then expected_monthly_recurring_revenue end
            as year_final_expected_monthly_recurring_revenue,
        case when product_year = order_form_duration_years then expected_recurring_revenue end as year_final_expected_recurring_revenue,
        case when product_year = order_form_duration_years then expected_one_time_revenue end as year_final_expected_one_time_revenue,
        case when product_year = order_form_duration_years then expected_revenue end as year_final_expected_revenue,
        case when product_year = order_form_duration_years then expected_primary_recurring_quantity end
            as year_final_expected_primary_recurring_quantity

    from union_sources
)

select *
from final
