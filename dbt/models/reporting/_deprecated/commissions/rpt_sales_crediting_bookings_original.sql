-- rpt_sales_crediting_bookings_original.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly'],
    enabled = false
) }}

-- Importing CTEs Section
with fact_invoices as (
    select *
    from {{ ref('int_sales_invoice_settlement') }}
),

salesforce_opportunity as (
    select *
    from {{ ref('salesforce_opportunities') }}
),

salesforce_accounts as (
    select *
    from {{ ref('salesforce_accounts') }}
),

dim_organization as (
    select *
    from {{ ref('dim_organization') }}
),

dim_profile as (
    select *
    from {{ ref('dim_profile') }}
),

stg_salesforce_deel__opportunities_daily as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities_daily') }}
),

prepaid_billing_client_contracts as (
    select *
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

prepaid_billing_periods as (
    select *
    from {{ ref('stg_deel_public__prepaid_billing_periods') }}
),

salesforce_quote as (
    select *
    from {{ ref('stg_salesforce_deel__quotes' ) }}
),

salesforce_opportunity_line_item as (
    select *
    from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
),

salesforce_product_info as (
    select *
    from {{ ref('stg_salesforce_deel__product_info') }}
),

rpt_credit_owner_meta as (
    select *
    from {{ ref('rpt_credit_owner_meta_daily') }}
),

dim_date as (
    select distinct date_trunc('month', date) as reporting_month
    from {{ ref('dim_date') }}
),

product_code_mapping as (
    select *
    from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

deel_it_credits as (
    select
        organization_id,
        company_name,
        account_id,
        opportunity_id,
        opportunity_stage,
        opportunity_owner_id,
        null as superseded_opportunity_id,
        original_opportunity_id,
        global_payroll_account_owner_id,
        opportunity_hr_solutions_consultant_id,
        global_payroll_solution_engineer_user_id,
        peo_solutions_consultant_id,
        account_owner_id,
        quote_number,
        quote_status,
        prepaid_contract_ids,
        quote_payment_frequency,
        quote_agreement_term,
        product_first_start_month,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        superseding_product_type,
        is_product_credit_eligible,
        is_product_sor,
        product_code,
        primary_product_code,
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,
        signed_date as first_contract_created_at,
        signed_date as first_payment_at,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        total_commitment_usd,
        prior_commitment_usd,
        incremental_commitment_usd,
        is_superseding,
        is_sales_led_renewal,
        is_superseded,
        is_renewed,
        has_valid_contract,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        is_monthly_in_arrears,
        is_contract_in_other_org,
        null as org_ids_with_contracts
    from {{ ref('int_sales_crediting_bookings_deel_it') }}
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

admin_prepaid_contract_periods as ( -- Retrieves all prepaid contracts from admin with their respective installments & invoices
    select
        cc.organization_id,
        cc.prepaid_billing_client_contract_id,
        cc.sync_reference,
        bp.prepaid_billing_period_id as period_id,
        cc.status as contract_status,
        cc.is_superseding,
        iff( -- Some non-superseding contracts have this field filled with the original Opp ID (sync_reference)
            cc.is_superseding and cc.superseding_sync_reference != cc.sync_reference,
            cc.superseding_sync_reference,
            null
        ) as superseding_sync_reference,
        concat(
            cc.prepaid_billing_client_contract_id,
            '(' || left(cc.status, 1) || ')'
        ) as contract_id_with_status,
        cc.billing_frequency,
        cc.created_at as contract_created_at,
        cc.start_date::date as contract_start_date,
        cc.end_date::date as contract_end_date,
        datediff('year', cc.start_date, cc.end_date) as contract_lenth_years,
        floor(datediff('month', cc.start_date::date, bp.start_date::date) / 12 + 1) as year,
        dense_rank() over (partition by cc.prepaid_billing_client_contract_id order by bp.start_date) as period,
        bp.start_date::date as period_start_date,
        bp.end_date::date as period_end_date,
        bp.invoice_id,
        fi.status as invoice_status,
        fi.issued_at as invoice_issued_at,
        fi.is_payment_settled,
        case
            when fi.paid_at < '2024-12-01' then fi.paid_at
            when fi.is_paid_within_x_hours or fi.is_within_payment_window then fi.paid_at
            else fi.money_received_at
        end as invoice_paid_at, -- this is to ensure we are only crediting when the money has been recieved by Deel. This was impleneted in December so is valid from 1/12/24
        convert_timezone('UTC', dp.timezone, cc.created_at::timestamp) as contract_created_at_local,
        convert_timezone('UTC', dp.timezone, invoice_paid_at::timestamp) as invoice_paid_at_local
    from prepaid_billing_client_contracts as cc
        left join prepaid_billing_periods as bp
            on
                cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
        left join fact_invoices as fi
            on bp.invoice_id = fi.invoice_id
        left join dim_organization as do
            on cc.organization_id = do.organization_id
        left join dim_profile as dp
            on do.poc_profile_id = dp.profile_id
),

admin_of_grouped as ( -- Groups admin contracts on opportunity level
    select
        sync_reference as opportunity_id,
        boolor_agg(is_superseding) as is_superseding, -- One Opp cannot create superseding and non-superseding contracts
        not booland_agg(contract_status in ('CANCELLED', 'TERMINATED')) as has_valid_contract,
        listagg(distinct contract_id_with_status, ', ') within group (order by contract_id_with_status) as prepaid_contract_ids,
        max(superseding_sync_reference) as superseded_opportunity_id, -- For now we assume each Opp supersedes over only 1 Opp. TO BE CHANGED
        array_agg(distinct organization_id) as organization_ids_array,
        listagg(distinct organization_id, ', ') within group (order by organization_id) as organization_ids,

        min(contract_created_at)::timestamp as first_contract_created_at,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at, null))::timestamp as first_payment_at,

        min(contract_created_at_local)::timestamp as first_contract_created_at_local,
        min(iff(invoice_status not in ('failed', 'refunded'), invoice_paid_at_local, null))::timestamp as first_payment_at_local
    from admin_prepaid_contract_periods
    group by all
),

superseded_order_forms as ( -- CTE that lists all the superseded OFs
    select distinct
        superseding_sync_reference as superseded_opportunity_id,
        true as is_superseded
    from admin_prepaid_contract_periods
    where
        is_superseding
        and contract_status != 'CANCELLED'
        and sync_reference != superseding_sync_reference
),

original_order_forms as ( -- CTE that lists all the renewed OFs
    select distinct
        o.opportunity_id,
        s.value::string as original_opportunity_id,
        true as is_renewed
    from salesforce_opportunity as o,
        lateral flatten(input => split(o.original_order_form_opportunity_ids, ',')) as s
    where o.is_sales_led_renewal
),

sfdc_order_forms as ( -- Joins SFDC and Admin on Order form level
    select
        so.account_id,
        so.opportunity_id,
        so.stage_name as opportunity_stage,
        so.opportunity_owner_id,
        so.global_payroll_account_owner_id,
        so.opportunity_hr_solutions_consultant_id,
        so.global_payroll_solution_engineer_user_id,
        so.peo_solutions_consultant_id,
        sq.quote_number,
        sq.quote_id,
        sq.quote_name,
        so.deal_type,
        sq.quote_status,
        so.quote_agreement_term,
        regexp_replace(so.quote_agreement_term, '[^0-9]') as quote_agreement_term_years,
        so.quote_payment_frequency,
        sq.quote_start_date,
        sq.quote_end_date,
        so.closed_won_date,
        sd.signed_at,
        coalesce(admin.is_superseding, false) as is_superseding,
        coalesce(so.is_sales_led_renewal, false) as is_renewal,
        ro_.original_opportunity_id,
        ro.is_renewed,
        admin.prepaid_contract_ids,
        admin.first_contract_created_at,
        admin.first_payment_at,
        admin.first_contract_created_at_local,
        admin.first_payment_at_local,
        admin.has_valid_contract,
        admin.organization_ids_array,
        admin.organization_ids,
        admin.superseded_opportunity_id,
        admin.first_payment_at is not null as is_paid,
        ss.is_superseded,
        so.billing_term,
        so.opportunity_type

    from salesforce_opportunity as so
        left join salesforce_quote as sq
            on so.quote_number = sq.quote_number
        left join sfdc_sign_date as sd
            on so.opportunity_id = sd.opportunity_id
        left join admin_of_grouped as admin
            on so.opportunity_id = admin.opportunity_id
        left join superseded_order_forms as ss
            on so.opportunity_id = ss.superseded_opportunity_id
        left join original_order_forms as ro
            on so.opportunity_id = ro.original_opportunity_id
        left join original_order_forms as ro_
            on so.opportunity_id = ro_.opportunity_id
    where
        so.deal_type = 'Committed'
        and (
            sq.quote_status = 'Won'
            or admin.first_contract_created_at is not null
            or ro.is_renewed
        ) -- Take only DH Won or Synced Opps to account for offline admin contract creation
    qualify (row_number() over (partition by so.opportunity_id order by ro_.original_opportunity_id) = 1) -- this will be removed to allow for multiple opps to be used in the incremental logic 
),

sfdc_of_line_items as ( -- Explodes Order Froms into line items to get Product details & dates
    select
        so.*,

        pr.product_code,
        pr.product_name as product_name_sfdc,
        pcm.primary_product_code,
        pcm.product_category_comp,
        pcm.is_product_sor,
        pcm.is_product_credit_eligible,
        pr.product_code in ('GP End of the Year Report') as is_annual_product,

        ol.order_form_start_date as product_start_date,
        ol.order_form_end_date as product_end_date,
        ol.cross_sell_eligibility as product_cross_sell_eligibility,
        ol.line_item_country_name as line_item_country,
        coalesce(ol.order_form_duration, datediff(month, ol.order_form_start_date, ol.order_form_end_date) + 1) as product_duration, -- the +1 is needed due to the manual input of product start and end for renewals
        ol.dealhub_quantity as product_quantity,
        ol.total_price,

        date_trunc(
            month,
            case
                when is_annual_product
                    then date_from_parts(year(ol.order_form_start_date), 12, 1)
                else coalesce(ol.order_form_start_date, so.quote_start_date)
            end
        ) as line_item_start_month,
        date_trunc(
            month,
            case
                when is_annual_product
                    then line_item_start_month
                when ol.order_form_end_date is not null
                    then dateadd('month', product_duration - 1, line_item_start_month)
                when ol.order_form_end_date is null and ol.order_form_start_date is not null
                    then ol.order_form_start_date
                else so.quote_start_date
            end
        ) as line_item_end_month,
        datediff(month, line_item_start_month, line_item_end_month) + 1 as calculated_duration

    from sfdc_order_forms as so
        left join salesforce_opportunity_line_item as ol
            on
                so.opportunity_id = ol.opportunity_id
        left join salesforce_product_info as pr
            on ol.product_id = pr.product_name_id
        left join product_code_mapping as pcm
            on pr.product_code = pcm.domain_product_name
),

monthly_line_items as ( -- Splits each OF line item into monthly based on the start and end dates
    select
        li.*,

        case
            when lower(li.product_cross_sell_eligibility) = 'existing'
                then 'existing_product'
            when li.product_category_comp = 'OTHER'
                then 'na'
            when lower(li.product_cross_sell_eligibility) = 'cross-sell'
                then 'cross_sell'
        end as product_credit_type,

        dd.reporting_month,
        li.total_price / nullifzero(ceil(li.calculated_duration)) as committed_usd

    from sfdc_of_line_items as li
        left join dim_date as dd
            on
                li.line_item_start_month <= dd.reporting_month
                and li.line_item_end_month >= dd.reporting_month
),

monthly_products as ( -- Aggregates monthly line items into monthly opportunity product level
    select
        account_id,
        opportunity_id,
        quote_start_date,
        is_paid,
        is_superseding,
        is_renewal,
        is_renewed,
        original_opportunity_id,
        superseded_opportunity_id,
        product_code,
        product_name_sfdc,
        product_category_comp,
        is_product_sor,
        is_product_credit_eligible,
        primary_product_code,
        product_credit_type,
        reporting_month,
        min(product_start_date) as product_first_start_date,
        sum(committed_usd) as committed_usd
    from monthly_line_items
    group by all
),

run_rate_working as (
    select distinct
        opportunity_id,
        product_code,
        last_value(committed_usd) over (partition by opportunity_id, product_code order by reporting_month desc) as run_rate_revenue
    from monthly_products
    where is_renewed
),

account_opp_product_spine as ( -- Creates a spine where each opp can potentially have all months and product of the related account
    select distinct
        t1.account_id,
        t2.opportunity_id,
        t2.quote_start_date,
        t2.is_superseding,
        t2.is_renewal,
        t2.superseded_opportunity_id,
        t2.original_opportunity_id,
        t1.product_code,
        t1.product_name_sfdc,
        t1.product_category_comp,
        t1.is_product_sor,
        t1.is_product_credit_eligible,
        t1.primary_product_code,
        t1.reporting_month
    from monthly_products as t1
        left join monthly_products as t2
            on t1.account_id = t2.account_id
),

monthly_incremental as ( -- Joins the current and past OFs to the spine to calculate incremental value in superseding OFs
    select
        sp.account_id,
        sp.opportunity_id,
        sp.is_superseding,
        sp.is_renewal,
        sp.superseded_opportunity_id,
        sp.original_opportunity_id,
        sp.product_code,
        sp.product_name_sfdc,
        sp.product_category_comp,
        sp.is_product_sor,
        sp.is_product_credit_eligible,
        sp.primary_product_code,
        coalesce(curr.product_credit_type, past.product_credit_type) as product_credit_type,
        sp.reporting_month,
        coalesce(curr.product_first_start_date, past.product_first_start_date) as product_first_start_date,
        date_trunc(
            'month',
            case
                when not sp.is_superseding
                    then least_ignore_nulls( -- There are cases where quote start is after than product start
                        sp.quote_start_date,
                        min(curr.product_first_start_date) over (partition by sp.opportunity_id, sp.product_category_comp)
                    )
                when curr.product_credit_type = 'cross_sell'
                    then coalesce(
                        min(curr.product_first_start_date) over (partition by sp.opportunity_id, sp.product_category_comp),
                        min(past.product_first_start_date) over (partition by sp.opportunity_id, sp.product_category_comp)
                    )
                else coalesce(curr.quote_start_date, past.quote_start_date)
            end
        ) as starting_rollup_month,

        datediff(month, starting_rollup_month, sp.reporting_month) + 1 as product_month,
        rrw.run_rate_revenue,
        ceil(product_month / 12) as product_year,
        coalesce(curr.committed_usd, 0) as current_committed_usd,
        coalesce(past.committed_usd, 0) as past_committed_usd,
        coalesce(rrw.run_rate_revenue, 0) as run_rate_usd,
        past_committed_usd + run_rate_usd as prior_usd,
        case
            when sp.is_renewal and product_year = 1 then (current_committed_usd - run_rate_usd)
            when sp.is_superseding then current_committed_usd - past_committed_usd
        end as incremental_committed_usd

    from account_opp_product_spine as sp
        left join monthly_products as curr
            on
                sp.account_id = curr.account_id
                and sp.opportunity_id = curr.opportunity_id
                and sp.product_code = curr.product_code
                and sp.reporting_month = curr.reporting_month
        left join monthly_products as past
            on
                sp.account_id = past.account_id
                and sp.superseded_opportunity_id = past.opportunity_id
                and sp.product_code = past.product_code
                and sp.reporting_month = past.reporting_month
                and sp.is_superseding
                and past.is_paid
        left join run_rate_working as rrw
            on
                sp.original_opportunity_id = rrw.opportunity_id
                and sp.product_code = rrw.product_code

    where coalesce(curr.committed_usd, past.committed_usd) is not null
),

pivoted_credits as ( -- Pivots the yearly values based on buckets of 12 months
    select
        account_id,
        opportunity_id,
        is_superseding,
        is_renewal,
        product_code,
        product_name_sfdc,
        product_category_comp,
        is_product_sor,
        is_product_credit_eligible,
        primary_product_code,
        product_credit_type,
        min(product_first_start_date) as product_first_start_date,

        case
            when is_superseding and sum(current_committed_usd) > 0 and sum(past_committed_usd) = 0
                then 'added'
            when is_superseding and sum(current_committed_usd) = 0 and sum(past_committed_usd) > 0
                then 'removed'
            when is_superseding and sum(current_committed_usd) = sum(past_committed_usd)
                then 'flat'
            when is_superseding and sum(current_committed_usd) > sum(past_committed_usd)
                then 'expanded'
            when is_superseding and sum(current_committed_usd) < sum(past_committed_usd)
                then 'retracted'
            when not is_superseding
                then 'na'
        end as superseding_product_type,

        iff(
            is_superseding or is_renewal,
            sum(iff(product_year = 1, incremental_committed_usd, 0)),
            sum(iff(product_year = 1, current_committed_usd, 0))
        ) as year_1,
        iff(
            is_superseding,
            sum(iff(product_year = 2, incremental_committed_usd, 0)),
            sum(iff(product_year = 2, current_committed_usd, 0))
        ) as year_2,
        iff(
            is_superseding,
            sum(iff(product_year = 3, incremental_committed_usd, 0)),
            sum(iff(product_year = 3, current_committed_usd, 0))
        ) as year_3,
        iff(
            is_superseding,
            sum(iff(product_year = 4, incremental_committed_usd, 0)),
            sum(iff(product_year = 4, current_committed_usd, 0))
        ) as year_4,
        iff(
            is_superseding,
            sum(iff(product_year = 5, incremental_committed_usd, 0)),
            sum(iff(product_year = 5, current_committed_usd, 0))
        ) as year_5,

        sum(current_committed_usd) as total_commitment_usd,
        sum(iff(is_superseding or is_renewal, prior_usd, 0)) as prior_commitment_usd,
        iff(
            is_superseding or is_renewal,
            sum(current_committed_usd) - sum(prior_usd),
            0
        ) as incremental_commitment_usd

    from monthly_incremental
    group by all
),

core_credits as ( -- Define the Core AE crediting lines and related OF attributes
    select
        do.organization_id,
        coalesce(do.account_name, sa.account_name, do.name) as company_name,
        pc.account_id,
        pc.opportunity_id,
        sof.opportunity_stage,
        sof.opportunity_owner_id,
        sof.superseded_opportunity_id,
        sof.original_opportunity_id,
        sof.global_payroll_account_owner_id,
        sof.opportunity_hr_solutions_consultant_id,
        sof.global_payroll_solution_engineer_user_id,
        sof.peo_solutions_consultant_id,
        sa.account_owner_id_current as account_owner_id,
        sof.quote_number,
        sof.quote_status,
        sof.prepaid_contract_ids,
        sof.quote_payment_frequency,
        sof.quote_agreement_term,
        date_trunc('month', pc.product_first_start_date) as product_first_start_month,
        pc.product_name_sfdc,
        pc.product_category_comp,
        pc.product_credit_type,
        pc.superseding_product_type,
        pc.is_product_credit_eligible,
        pc.is_product_sor,
        pc.product_code,
        pc.primary_product_code,

        sof.closed_won_date::date as closed_won_date,
        sof.signed_at::date as signed_date,
        sof.first_contract_created_at_local::date as first_contract_created_date,
        sof.first_payment_at_local::date as first_payment_date,

        sof.first_contract_created_at,
        sof.first_payment_at,

        pc.year_1,
        pc.year_2,
        pc.year_3,
        pc.year_4,
        pc.year_5,
        pc.total_commitment_usd,
        pc.prior_commitment_usd,
        pc.incremental_commitment_usd,

        pc.is_superseding,
        pc.is_renewal,
        coalesce(sof.is_superseded, false) as is_superseded,
        coalesce(sof.is_renewed, false) as is_renewed,

        coalesce(sof.has_valid_contract, false) as has_valid_contract,
        (sof.signed_at is not null) as is_signed,
        (sof.opportunity_stage = 'Closed Won') as is_closed_won,
        (sof.first_contract_created_at is not null) as is_synced,
        (sof.first_payment_at is not null) as is_payment_initiated,
        (sof.billing_term = 'Monthly in Arrears') as is_monthly_in_arrears,

        case
            when do.organization_id is null and sof.organization_ids_array is not null
                then true
            when do.organization_id is not null and sof.organization_ids_array is null
                then false
            else not array_contains(do.organization_id, sof.organization_ids_array)
        end as is_contract_in_other_org,
        sof.organization_ids as org_ids_with_contracts

    from pivoted_credits as pc
        left join sfdc_order_forms as sof
            on pc.opportunity_id = sof.opportunity_id
        left join dim_organization as do
            on pc.account_id = do.account_id
        left join salesforce_accounts as sa
            on pc.account_id = sa.account_id

    where
        not (pc.total_commitment_usd = 0 and pc.prior_commitment_usd = 0)
        and sof.opportunity_type != 'Auto-Renewal'

),

core_specialist_double_credit as ( -- Duplicates the records for Speciliast AE crediting
    select
        'CORE' as crediting_owner_type,
        'CORE' as crediting_owner_subtype,
        *
    from core_credits

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ACCOUNT_OWNER' as crediting_owner_subtype,
        *
    from core_credits
    where product_category_comp in ('GP', 'US_PAYROLL', 'ENGAGE')

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'SOLUTIONS_CONSULTANT' as crediting_owner_subtype,
        *
    from core_credits
    where product_category_comp in ('GP', 'US_PAYROLL', 'PEO')

    union all

    select
        'CORE' as crediting_owner_type,
        'CORE' as crediting_owner_subtype,
        *
    from deel_it_credits

    union all

    select
        'SPECIALIST' as crediting_owner_type,
        'ACCOUNT_OWNER' as crediting_owner_subtype,
        *
    from deel_it_credits
),

original as ( -- Joins owner data and stipulates crediting rules
    select
        {{ dbt_utils.generate_surrogate_key(['dc.organization_id', 'dc.opportunity_id', 'dc.product_name_sfdc', 'dc.crediting_owner_subtype', 'dc.product_credit_type']) }} as uid, -- noqa

        -- Fields for Credit Audit
        case
            when dc.crediting_owner_type = 'CORE'
                then (
                    dc.is_product_credit_eligible
                    and ((
                        dc.is_synced
                        and (dc.is_payment_initiated)
                        and (dc.has_valid_contract or dc.is_superseded)
                    )
                    or (dc.is_monthly_in_arrears and dc.is_signed))
                )
            when dc.crediting_owner_type = 'SPECIALIST'
                then (
                    dc.is_product_credit_eligible
                    and (
                        dc.is_signed
                        or dc.is_synced
                    )
                )
        end as is_credited,
        dc.is_monthly_in_arrears,
        dc.is_superseding,
        dc.is_superseded,
        dc.is_renewal,
        dc.is_renewed,

        dc.is_product_credit_eligible,
        dc.is_signed,
        dc.is_closed_won,
        dc.is_synced,
        dc.is_payment_initiated,
        dc.has_valid_contract,
        dc.is_contract_in_other_org,
        dc.org_ids_with_contracts,

        -- Fields for OF meta & crediting rules
        dc.account_id,
        dc.organization_id,
        dc.opportunity_stage,
        dc.company_name,
        dc.opportunity_id,
        dc.original_opportunity_id as renewed_opp_id,
        coalesce(dc.superseded_opportunity_id, dc.original_opportunity_id) as original_opportunity_id,
        dc.quote_number,
        dc.quote_status,
        dc.prepaid_contract_ids,
        dc.crediting_owner_type,
        case
            when dc.crediting_owner_type = 'CORE' and dc.product_category_comp != 'DEEL_IT'
                then dc.opportunity_owner_id -- all non deel it opps have the owner as the core ae
            when dc.crediting_owner_type = 'CORE' and dc.product_category_comp = 'DEEL_IT'
                then dc.account_owner_id -- all deel it opps have the owner as the specialist ae
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product_category_comp = 'DEEL_IT'
                then dc.opportunity_owner_id -- deel it specialist is the opp owner here
            when dc.crediting_owner_subtype = 'ACCOUNT_OWNER' and dc.product_category_comp in ('GP', 'US_PAYROLL')
                then dc.global_payroll_account_owner_id
            when dc.crediting_owner_subtype = 'SOLUTIONS_CONSULTANT' and dc.product_category_comp in ('GP', 'US_PAYROLL')
                then dc.global_payroll_solution_engineer_user_id
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product_category_comp = 'PEO'
                then dc.peo_solutions_consultant_id
            when dc.crediting_owner_type = 'SPECIALIST' and dc.product_category_comp = 'ENGAGE'
                then dc.opportunity_hr_solutions_consultant_id
        end as original_credited_owner_id,
        dc.quote_payment_frequency,
        dc.quote_agreement_term,
        dc.product_first_start_month,
        dc.product_name_sfdc,
        dc.product_category_comp,
        dc.product_code,
        dc.product_credit_type,
        dc.superseding_product_type,
        dc.is_product_sor,
        dc.primary_product_code,
        dc.closed_won_date,
        dc.signed_date,
        dc.first_contract_created_date,
        dc.first_payment_date,
        case
            when dc.crediting_owner_type = 'CORE' and is_credited and dc.is_monthly_in_arrears then dc.signed_date
            when dc.crediting_owner_type = 'CORE' and is_credited then dc.first_payment_date
            when dc.crediting_owner_type = 'SPECIALIST' then least_ignore_nulls(dc.signed_date, dc.first_contract_created_date)
            when not is_credited and not dc.is_payment_initiated then current_date
            else dc.first_payment_date
        end as credit_at,
        to_varchar(credit_at, 'yyyy-MM') as crediting_month,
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
        dc.total_commitment_usd,
        dc.prior_commitment_usd,
        dc.incremental_commitment_usd,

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
        left join rpt_credit_owner_meta as om
            on
                original_credited_owner_id = om.user_id
                and owner_meta_date = om.partition_date

    where original_credited_owner_id is not null
)

select * from original
