-- rpt_sales_crediting_bookings_original

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

-- Importing CTEs Section
with
fact_invoices as (select * from {{ ref('fact_invoices') }}),

fact_revenues as (select * from {{ ref('fact_revenues') }}),

salesforce_opportunity as (select * from {{ ref('salesforce_opportunities') }}),

salesforce_accounts as (select * from {{ ref('salesforce_accounts') }}),

dim_organization as (select * from {{ ref('dim_organization') }}),

dim_profile as (select * from {{ ref('dim_profile') }}),

stg_salesforce_deel__opportunities_daily as (select * from {{ ref('stg_salesforce_deel__opportunities_daily') }}),

prepaid_billing_client_contracts as (select * from {{ source('deel_public','prepaid_billing_client_contracts') }}),

prepaid_billing_periods as (select * from {{ source('deel_public','prepaid_billing_periods') }}),

raw_salesforce_opportunity as (select * from {{ source('salesforce','opportunity') }}),

salesforce_quote as (select * from {{ source('salesforce','quote') }}),

salesforce_quote_line_item as (select * from {{ source('salesforce','quote_line_item') }}),

salesforce_product_2 as (select * from {{ source('salesforce','product_2') }}),

rpt_credit_owner_meta as (select * from {{ ref('rpt_credit_owner_meta_daily') }}),

sfdc_sign_date as ( -- Gets the signature date - Uses daily snapshots for fallback
    select
        od.id as opportunity_id,
        coalesce(min(so.signed_contract_date_c), min(od.partition_date)) as signed_at
    from stg_salesforce_deel__opportunities_daily as od
        left join raw_salesforce_opportunity as so
            on od.id = so.id
    where od.deal_room_status_c = 'WON'
    group by 1
),

admin_prepaid_contract_periods as ( -- Retrieves all prepaid contracts from admin with their respective installments & invoices
    select
        cc.organization_id,
        cc.id as prepaid_billing_client_contract_id,
        cc.sync_reference,
        bp.id as period_id,
        cc.status as contract_status,
        concat(
            cc.id,
            '(' || left(cc.status, 1) || ')'
        ) as contract_id_with_status,
        cc.billing_frequency,
        cc.created_at as contract_created_at,
        cc.start_date::date as contract_start_date,
        cc.end_date::date as contract_end_date,
        datediff('year', cc.start_date, cc.end_date) as contract_lenth_years,
        floor(datediff('month', cc.start_date::date, bp.start_date::date) / 12 + 1) as year,
        dense_rank() over (partition by cc.id order by bp.start_date) as period,
        bp.start_date::date as period_start_date,
        bp.end_date::date as period_end_date,
        bp.invoice_id,
        fi.status as invoice_status,
        fi.issued_at as invoice_issued_at,
        fi.paid_at as invoice_paid_at

    from prepaid_billing_client_contracts as cc
        left join prepaid_billing_periods as bp
            on
                cc.id = bp.prepaid_billing_client_contract_id
                and not bp._fivetran_deleted
        left join fact_invoices as fi
            on bp.invoice_id = fi.invoice_id
),

admin_of_grouped as ( -- Groups admin contracts on opportunity level
    select
        organization_id,
        sync_reference as opportunity_id,
        not booland_agg(contract_status in ('CANCELLED', 'TERMINATED')) as has_valid_contract,
        listagg(distinct contract_id_with_status, ', ') within group (order by contract_id_with_status) as prepaid_contract_ids,
        min(contract_created_at)::timestamp as first_contract_created_at,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at, null))::timestamp as first_payment_at
    from admin_prepaid_contract_periods
    group by all
),

admin_orgs_per_opp as ( -- Evaluate a list of existing contract Orgs per Opportunity
    select
        opportunity_id,
        array_agg(distinct organization_id) as organization_ids_array,
        listagg(distinct organization_id, ', ') within group (order by organization_id) as organization_ids
    from admin_of_grouped
    group by all
),

sfdc_of_line_items as ( -- Gets the quote line items for all DH Won Committed Opportunities
    select
        so.account_id,
        so.opportunity_id,
        so.stage_name as opportunity_stage,
        so.opportunity_owner_id,
        sq.quote_number,
        sq.id as quote_id,
        sq.name as quote_name,
        sq.dh_quote_status_c as quote_status,
        so.quote_agreement_term,
        regexp_replace(so.quote_agreement_term, '[^0-9]') as quote_agreement_term_years,
        so.quote_payment_frequency,
        so.closed_won_date,
        sd.signed_at,
        case
            when ql.year_c is not null
                then regexp_replace(ql.year_c, '[^0-9]')
            when
                pr.product_code in (
                    'ESU',
                    'Parallel Payroll Fee',
                    'PAY-SU',
                    'PAY-SU-PC',
                    'PAY-OB',
                    'Managed HR',
                    'MOB-SA',
                    'Loyalty Credit',
                    'PEO Implementation Fee',
                    'GCS-2'
                )
                then 1
            else 0
        end as year,
        pr.product_code,
        pr.name as product_name_sfdc,
        case
            when pr.product_code in ('EOR', 'MOB-EOR')
                then 'EOR'
            when pr.product_code = 'IC'
                then 'CONTRACTOR'
            when pr.product_code in ('SHD', 'SHD-A', 'SHA_A')
                then 'SHIELD'
            when pr.product_code in ('ESU', 'ESU-L')
                then 'ENTITY_SETUP'
            when pr.product_code in ('Parallel Payroll Fee', 'PAY-SU', 'PAY-SU-PC', 'PAY-OB', 'GP', 'Managed HR', 'PRC', 'PTF', 'UK Payroll')
                then 'GP'
            when pr.product_code in ('PEO-T1', 'PEO-T2')
                then 'PEO'
            when pr.product_code = 'IC-P'
                then 'PREMIUM'
            when pr.product_code = 'USP'
                then 'US_PAYROLL'
            when pr.product_code = 'ENG'
                then 'ENGAGE'
            when pr.product_code = 'EAS'
                then 'EQUITY'
            when pr.product_code in ('GCS-1', 'GCS-2')
                then 'CONSULTING'
            else 'OTHER'
        end as product_category_comp,
        pr.product_code not in (
            'GP End of the Year Report',
            'Loyalty Credit',
            'MOB-SA',
            'PEO Implementation Fee',
            'Franchise Registration Setup & Service Fee',
            'Payroll Registration Setup & Service Fee'
        ) as is_product_credit_eligible,
        {# pr.product_code in (
            'ENG',
            'ESU',
            'EOR',
            'ESU-L',
            'EAS',
            'GP',
            'IC',
            'Managed HR',
            'PEO-T2',
            'PEO-T1',
            'IC-P',
            'SHD',
            'SHD-A',
            'USP',
            'GCS-2'
        ) as is_cross_sell_elegible, #}
        pr.product_code in ('ENG', 'GP', 'PEO-T1', 'PEO-T2', 'USP') as is_product_sor,

        ql.start_date_c as product_start_date,

        ql.country_c,

        ql.dealhub_duration_c as duration,
        ql.dealhub_quantity_c as quantity,
        ql.item_net_price_c as total_price


    from salesforce_opportunity as so
        left join salesforce_quote as sq
            on so.quote_number = sq.quote_number
        left join salesforce_quote_line_item as ql
            on
                sq.id = ql.quote_id
                and not ql.is_deleted
        left join salesforce_product_2 as pr
            on ql.product_2_id = pr.id
        left join sfdc_sign_date as sd
            on so.opportunity_id = sd.opportunity_id
    where so.deal_type = 'Committed'
    -- and sq.dh_quote_status_c = 'Won'
),

sfdc_opp_pivot_year as ( -- Aggregates SFDC OFs on opportunity and product level, pivoting year values
    select
        account_id,
        opportunity_id,
        opportunity_stage,
        opportunity_owner_id,
        quote_id,
        quote_number,
        quote_status,
        quote_name,
        quote_payment_frequency,
        quote_agreement_term,
        quote_agreement_term_years,
        closed_won_date,
        signed_at,
        min(product_start_date) as product_first_start_date,
        product_name_sfdc,
        product_category_comp,
        is_product_credit_eligible,
        {# is_cross_sell_elegible, #}
        is_product_sor,

        sum(iff(year = 0, total_price / quote_agreement_term_years, 0)) as year_0_split,
        sum(iff(year = 1, total_price, 0)) + iff(quote_agreement_term_years >= 1, year_0_split, 0) as year_1,
        sum(iff(year = 2, total_price, 0)) + iff(quote_agreement_term_years >= 2, year_0_split, 0) as year_2,
        sum(iff(year = 3, total_price, 0)) + iff(quote_agreement_term_years >= 3, year_0_split, 0) as year_3,
        sum(iff(year = 4, total_price, 0)) + iff(quote_agreement_term_years >= 4, year_0_split, 0) as year_4,
        sum(iff(year = 5, total_price, 0)) + iff(quote_agreement_term_years >= 5, year_0_split, 0) as year_5
    from sfdc_of_line_items
    group by all
),

existing_product_fees as ( -- Gets the monthly past payments for all product categories
    select
        fr.organization_id,
        case
            when fr.revenue_stream_id = 115 then 'ENGAGE'
            when fr.revenue_stream_id = 111 then 'ENTITY_SETUP'
            when fr.revenue_stream_id = 9 then 'EOR'
            when fr.revenue_stream_id = 42 then 'EQUITY'
            when fr.revenue_stream_id in (36, 45, 46, 50, 51, 54, 78, 79, 80) then 'GP'
            when fr.revenue_stream_id = 28 then 'CONTRACTOR'
            when fr.revenue_stream_id = 73 then 'PEO'
            when fr.revenue_stream_id = 34 then 'PREMIUM'
            when fr.revenue_stream_id = 5 then 'SHIELD'
            when fr.revenue_stream_id in (63, 64) then 'US_PAYROLL'
            when fr.revenue_stream_id = 113 then 'CONSULTING'
        end as product_category_comp,
        date_trunc(month, fi.paid_at::date) as paid_month,
        max(fi.paid_at::date) as latest_paid_at
    from fact_revenues as fr
        left join fact_invoices as fi
            on fr.invoice_id = fi.invoice_id
    where
        fi.paid_at is not null
        and fi.status not in ('failed', 'refunded')
        and product_category_comp is not null
    group by all
),

existing_product_spine as ( -- Creates a monthly spine per org and existing product category
    select
        products.organization_id,
        dd.date as month,
        products.product_category_comp
    from analytics.dbt.dim_date as dd,
        lateral (select distinct
            organization_id,
            product_category_comp
        from existing_product_fees) as products
    where
        dd.day = 1
        and dd.date between '2023-06-01' and current_date
),

existing_products as ( -- Defines if a product category should be classified as existing (<= 6 months since last payment)
    select
        sp.organization_id,
        sp.month,
        sp.product_category_comp,
        max(pf.latest_paid_at)
            over (partition by sp.organization_id, sp.product_category_comp order by sp.month rows between unbounded preceding and 1 preceding)
            as last_paid_date,
        datediff('month', date_trunc('month', last_paid_date), sp.month) as months_since_last_fee_payment,
        coalesce(months_since_last_fee_payment, 100) <= 6 as is_existing_product
    from existing_product_spine as sp
        left join existing_product_fees as pf
            on
                sp.month = pf.paid_month
                and sp.product_category_comp = pf.product_category_comp
                and sp.organization_id = pf.organization_id
    qualify sp.month >= '2024-01-01'
),

sfdc_admin as ( -- Joins admin to SFDC OFs data
    select
        do.organization_id,
        coalesce(do.account_name, sa.account_name, do.name) as company_name,
        sfdc.account_id,
        sfdc.opportunity_id,
        sfdc.opportunity_stage,
        sfdc.opportunity_owner_id,
        sfdc.quote_number,
        sfdc.quote_status,
        admin.prepaid_contract_ids,
        sfdc.quote_payment_frequency,
        sfdc.quote_agreement_term,
        date_trunc('month', sfdc.product_first_start_date) as product_first_start_month,
        sfdc.product_name_sfdc,
        sfdc.product_category_comp,
        case
            when ep.is_existing_product
                then 'existing_product'
            when sfdc.product_category_comp != 'OTHER'
                {# when sfdc.is_cross_sell_elegible #}
                then 'cross_sell'
            else 'na'
        end as product_credit_type,
        sfdc.is_product_credit_eligible,
        sfdc.is_product_sor,

        sfdc.closed_won_date::date as closed_won_date,
        sfdc.signed_at::date as signed_date,
        convert_timezone('UTC', dp.timezone, admin.first_contract_created_at)::date as first_contract_created_date,
        convert_timezone('UTC', dp.timezone, admin.first_payment_at)::date as first_payment_date,

        admin.first_contract_created_at,
        admin.first_payment_at,

        sfdc.year_1,
        sfdc.year_2,
        sfdc.year_3,
        sfdc.year_4,
        sfdc.year_5,

        coalesce(admin.has_valid_contract, false) as has_valid_contract,
        (sfdc.signed_at is not null) as is_signed,
        (sfdc.opportunity_stage = 'Closed Won') as is_closed_won,
        (admin.first_contract_created_at is not null) as is_synced,
        (admin.first_payment_at is not null) as is_payment_initiated,
        case
            when do.organization_id is null and ao.organization_ids_array is not null
                then true
            when do.organization_id is not null and ao.organization_ids_array is null
                then false
            else not array_contains(do.organization_id, ao.organization_ids_array)
        end as is_contract_in_other_org,

        ao.organization_ids as org_ids_with_contracts,

        date_trunc(
            'month',
            least_ignore_nulls(
                product_first_start_month,
                admin.first_payment_at::date,
                sfdc.signed_at::date,
                admin.first_contract_created_at::date
            )
        ) as existing_product_base_month -- Used to compare with the last fee payment for existing prod classification

    from sfdc_opp_pivot_year as sfdc
        left join dim_organization as do
            on sfdc.account_id = do.account_id
        left join admin_of_grouped as admin
            on
                sfdc.opportunity_id = admin.opportunity_id
                and do.organization_id = admin.organization_id
        left join existing_products as ep
            on
                do.organization_id = ep.organization_id
                and sfdc.product_category_comp = ep.product_category_comp
                and existing_product_base_month = ep.month
        left join salesforce_accounts as sa
            on sfdc.account_id = sa.account_id
        left join admin_orgs_per_opp as ao
            on sfdc.opportunity_id = ao.opportunity_id
        left join dim_profile as dp
            on do.poc_profile_id = dp.profile_id

    where
        (sfdc.year_1 + sfdc.year_2 + sfdc.year_3 + sfdc.year_4 + sfdc.year_5) != 0 -- Removes all null records
        and (
            sfdc.quote_status = 'Won'
            or is_synced
        ) -- Take only DH Won or Synced Opps to account for offline admin contract creation
),

core_specialist_double_credit as ( -- Duplicates the records for Speciliast AE crediting
    select
        'CORE' as crediting_owner_type,
        'CORE' as crediting_owner_subtype,
        *
    from sfdc_admin

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ACCOUNT_OWNER' as crediting_owner_subtype,
        *
    from sfdc_admin
    where product_category_comp in ('GP', 'US_PAYROLL', 'ENGAGE')

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'SOLUTIONS_CONSULTANT' as crediting_owner_subtype,
        *
    from sfdc_admin
    where product_category_comp in ('GP', 'US_PAYROLL', 'PEO')
),

original as ( -- Joins owner data and stipulates crediting rules
    select
        {{ dbt_utils.generate_surrogate_key(['dc.organization_id', 'dc.opportunity_id', 'dc.product_name_sfdc', 'dc.crediting_owner_subtype']) }} as uid, -- noqa

        -- Fields for Credit Audit
        case
            when dc.crediting_owner_type = 'CORE'
                then (
                    dc.is_product_credit_eligible
                    and dc.is_synced
                    and dc.is_payment_initiated
                    and dc.has_valid_contract
                )
            when dc.crediting_owner_type = 'SPECIALIST'
                then (
                    dc.is_product_credit_eligible
                    and dc.has_valid_contract
                )
        end as is_credited,
        dc.is_product_credit_eligible,
        dc.is_signed,
        dc.is_closed_won,
        dc.is_synced,
        dc.is_payment_initiated,
        dc.has_valid_contract,
        dc.is_contract_in_other_org,
        dc.org_ids_with_contracts,

        -- Fields for OF meta & crediting rules
        to_varchar(
            case
                when not is_credited and dc.crediting_owner_type = 'CORE'
                    then greatest_ignore_nulls(dc.signed_date, dc.first_contract_created_date, dc.first_payment_date)
                when dc.crediting_owner_type = 'CORE'
                    then dc.first_payment_date
                when dc.crediting_owner_type = 'SPECIALIST'
                    then coalesce(least_ignore_nulls(dc.signed_date, dc.first_contract_created_date), current_date)
            end,
            'yyyy-MM'
        ) as crediting_month,
        dc.account_id,
        dc.organization_id,
        dc.opportunity_stage,
        dc.company_name,
        dc.opportunity_id,
        dc.quote_number,
        dc.quote_status,
        dc.prepaid_contract_ids,
        dc.crediting_owner_type,
        case
            when dc.crediting_owner_type = 'CORE'
                then dc.opportunity_owner_id
            when dc.crediting_owner_subtype = 'ACCOUNT_OWNER' and dc.product_category_comp in ('GP', 'US_PAYROLL')
                then so.global_payroll_account_owner_c
            when dc.crediting_owner_subtype = 'SOLUTIONS_CONSULTANT' and dc.product_category_comp in ('GP', 'US_PAYROLL')
                then so.global_payroll_solution_engineer_user_c
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product_category_comp = 'PEO'
                then so.peo_solutions_consultant_c
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product_category_comp = 'ENGAGE'
                then so.deel_hr_account_owner_c
        end as original_credited_owner_id,
        dc.quote_payment_frequency,
        dc.quote_agreement_term,
        dc.product_first_start_month,
        dc.product_name_sfdc,
        dc.product_category_comp,
        dc.product_credit_type,
        dc.is_product_sor,

        dc.closed_won_date,
        dc.signed_date,
        dc.first_contract_created_date,
        dc.first_payment_date,
        case
            when not is_credited then null
            when dc.crediting_owner_type = 'CORE' then dc.first_payment_date
            when dc.crediting_owner_type = 'SPECIALIST' then least_ignore_nulls(dc.signed_date, dc.first_contract_created_date)
        end as credit_at,

        dc.first_payment_at as first_payment_at_utc,

        coalesce(
            credit_at,
            greatest_ignore_nulls(
                dc.first_payment_at::date, -- Uses UTC date for join
                dc.signed_date,
                dc.first_contract_created_at::date -- Uses UTC date for join
            )
        )::date as owner_meta_date, -- Used to avoid null dates for the owner meta table join

        dc.year_1,
        dc.year_2,
        dc.year_3,
        dc.year_4,
        dc.year_5,

        -- Fields for Owner meta
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        om.owner_name as credited_owner_name,
        om.owner_email as credited_owner_email,
        om.owner_manager_sfdc as credited_owner_manager,
        om.owner_current_manager_email_deelhr as credited_owner_manager_email_deelhr,
        om.credited_owner_job_title

    from core_specialist_double_credit as dc
        left join raw_salesforce_opportunity as so
            on dc.opportunity_id = so.id
        left join rpt_credit_owner_meta as om
            on
                original_credited_owner_id = om.user_id
                and owner_meta_date = om.partition_date

    where original_credited_owner_id is not null
)

select * from original
