-- rpt_sales_crediting_bookings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

/*=========================================================================================================
  OF BOOKINGS CREDITING MODEL OVERHAUL
  AUTHOR: JULIANO GARCIA
=========================================================================================================*/

-- Importing CTEs Section
with
rpt_sales_crediting_bookings_original as (select * from {{ ref('rpt_sales_crediting_bookings_original') }}),

rpt_sales_crediting_bookings_original_daily as (select * from {{ ref('rpt_sales_crediting_bookings_original_daily') }}),

rpt_credit_owner_meta as (select * from {{ ref('rpt_credit_owner_meta_daily') }}),

audit_requests_flow as (select * from {{ ref('rpt_sales_audit_flow_bookings') }}),

override_mapped_audit_log_bookings as (select * from {{ ref('stg_google_sheets_deel__override_mapped_audit_log_bookings') }}),

sales_crediting_bookings_frozen as ( -- Get the snapshot of each month on the 3 business day of the following month
    select
        * exclude (partition_date),
        partition_date as snapshot_date
    from rpt_sales_crediting_bookings_original_daily
    where
        dayofweekiso(partition_date) not in (6, 7) -- Remove weekend snapshots
        and date_trunc(month, credit_at) = date_trunc(month, partition_date) - interval '1 month' -- Take only prior month to the snapshot date
    qualify dense_rank() over (partition by date_trunc(month, partition_date) order by partition_date) = 3 -- Takes 3rd business day
),

past_credited_deals as ( -- Builds a list of past credited Opportunities (by owner type)
    select distinct
        opportunity_id,
        crediting_owner_type
    from sales_crediting_bookings_frozen
    where is_credited
),

post_cancelled_deals as ( -- Gets a list of the delas credited in past months that now are cancelled
    select
        {{ dbt_utils.generate_surrogate_key(['o.uid', '-1']) }} as unique_key, -- creating a separate uid as this adds another line to the exisitng data to remove the revenue
        o.* exclude (uid, credit_at, crediting_month, is_credited, year_1, year_2, year_3, year_4, year_5),
        date_trunc('month', (select max(credit_at) from sales_crediting_bookings_frozen) + interval '1 month') as credit_at,
        to_varchar((select max(credit_at) from sales_crediting_bookings_frozen) + interval '1 month', 'yyyy-MM') as crediting_month,
        true as is_credited,
        o.year_1 * -1 as year_1,
        o.year_2 * -1 as year_2,
        o.year_3 * -1 as year_3,
        o.year_4 * -1 as year_4,
        o.year_5 * -1 as year_5
    from rpt_sales_crediting_bookings_original as o
        inner join past_credited_deals as p
            on
                o.opportunity_id = p.opportunity_id
                and o.crediting_owner_type = p.crediting_owner_type
    where
        (
            (
                not o.has_valid_contract
                and not o.is_superseded
                and not coalesce(o.is_monthly_in_arrears, false)
            )
            or
            (
                o.is_monthly_in_arrears
                and lower(o.quote_status) != 'won'
            )
        )
        and o.credit_at >= '2024-06-01'
),

sales_crediting_bookings_live as ( -- Unifies original table with cancelled contracts

    select
        * exclude (crediting_month, credit_at, is_credited, year_1, year_2, year_3, year_4, year_5),
        credit_at,
        crediting_month,
        is_credited,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5
    from rpt_sales_crediting_bookings_original
    where opportunity_id not in (select distinct opportunity_id from post_cancelled_deals)

    union all

    select *
    from post_cancelled_deals

),

sales_crediting_bookings as ( -- Fallback for all months where we don't have a frozen month
    select
        uid,
        coalesce(is_credited, true) as is_credited,
        is_superseding,
        is_product_credit_eligible,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        has_valid_contract,
        crediting_month,
        account_id,
        organization_id,
        company_name,
        opportunity_id,
        opportunity_stage,
        quote_number,
        quote_status,
        coalesce(prepaid_contract::string, prepaid_contract_ids)::string as prepaid_contract_ids,
        crediting_owner_type,
        original_credited_owner_id,
        coalesce(billing_frequency, quote_payment_frequency) as quote_payment_frequency,
        quote_agreement_term,
        product_name_sfdc,
        product_code,
        primary_product_code,
        coalesce(product, product_category_comp) as product_category_comp,
        product_credit_type,
        is_product_sor,
        closed_won_date,
        signed_date,
        coalesce(contract_created_at::date, first_contract_created_date) as first_contract_created_date,
        coalesce(first_payment_at::date, first_payment_date) as first_payment_date,
        credit_at as credit_date,
        year_1 as year_1_,
        year_2 as year_2_,
        year_3 as year_3_,
        year_4 as year_4_,
        year_5 as year_5_,
        total_commitment_usd as total_commitment_usd_,
        prior_commitment_usd as prior_commitment_usd_,
        incremental_commitment_usd,
        segment,
        region,
        sub_region,
        credited_owner_team,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_manager_email_deelhr,
        credited_owner_job_title,
        snapshot_date,
        false as is_live

    from sales_crediting_bookings_frozen
    qualify row_number() over (partition by uid order by snapshot_date) = 1 -- Takes the earliest date if there are 2 in the frozen

    union all

    select
        uid,
        is_credited,
        is_superseding,
        is_product_credit_eligible,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        has_valid_contract,
        crediting_month,
        account_id,
        organization_id,
        company_name,
        opportunity_id,
        opportunity_stage,
        quote_number,
        quote_status,
        prepaid_contract_ids::string as prepaid_contract_ids,
        crediting_owner_type,
        original_credited_owner_id,
        quote_payment_frequency,
        quote_agreement_term,
        product_name_sfdc,
        product_code,
        primary_product_code,
        product_category_comp,
        product_credit_type,
        is_product_sor,
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,
        credit_at as credit_date,
        year_1 as year_1_,
        year_2 as year_2_,
        year_3 as year_3_,
        year_4 as year_4_,
        year_5 as year_5_,
        total_commitment_usd as total_commitment_usd_,
        prior_commitment_usd as prior_commitment_usd_,
        incremental_commitment_usd,
        segment,
        region,
        sub_region,
        credited_owner_team,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_manager_email_deelhr,
        credited_owner_job_title,

        current_date as snapshot_date,
        true as is_live

    from sales_crediting_bookings_live
    where
        crediting_month not in (select distinct crediting_month from sales_crediting_bookings_frozen)
        and uid not in (select distinct uid from sales_crediting_bookings_frozen)
),

pre_audit as (
    select
        *,
        false as is_audit_override,
        null as audit_file_row
    from sales_crediting_bookings
),

audit_flow_adjustments as (
    select
        pre.uid,
        coalesce(post.is_credited, pre.is_credited) as is_credited,
        coalesce(post.is_superseding, pre.is_superseding) as is_superseding,
        coalesce(post.is_product_credit_eligible, pre.is_product_credit_eligible) as is_product_credit_eligible,
        coalesce(post.is_signed, pre.is_signed) as is_signed,
        coalesce(post.is_closed_won, pre.is_closed_won) as is_closed_won,
        coalesce(post.is_synced, pre.is_synced) as is_synced,
        coalesce(post.is_payment_initiated, pre.is_payment_initiated) as is_payment_initiated,
        coalesce(post.has_valid_contract, pre.has_valid_contract) as has_valid_contract,
        coalesce(post.crediting_month, pre.crediting_month) as crediting_month,
        coalesce(post.account_id, pre.account_id) as account_id,
        coalesce(post.organization_id, pre.organization_id) as organization_id,
        coalesce(post.company_name, pre.company_name) as company_name,
        coalesce(post.opportunity_id, pre.opportunity_id) as opportunity_id,
        coalesce(post.opportunity_stage, pre.opportunity_stage) as opportunity_stage,
        pre.quote_number,
        pre.quote_status,
        pre.prepaid_contract_ids,
        coalesce(post.crediting_owner_type, pre.crediting_owner_type) as crediting_owner_type,
        coalesce(post.credited_owner_id, om.user_id, pre.original_credited_owner_id) as credited_owner_id,
        pre.quote_payment_frequency,
        pre.quote_agreement_term,
        coalesce(post.product_name_sfdc, pre.product_name_sfdc) as product_name_sfdc,
        coalesce(post.product_code, pre.product_code) as product_code,
        coalesce(post.primary_product_code, pre.primary_product_code) as primary_product_code,
        coalesce(post.product_category_comp, pre.product_category_comp) as product_category_comp,
        coalesce(post.product_credit_type, pre.product_credit_type) as product_credit_type,
        coalesce(post.is_product_sor, pre.is_product_sor) as is_product_sor,
        coalesce(post.closed_won_date, pre.closed_won_date) as closed_won_date,
        coalesce(post.signed_date, pre.signed_date) as signed_date,
        pre.first_contract_created_date,
        coalesce(post.first_payment_date, pre.first_payment_date) as first_payment_date,
        coalesce(post.credit_date, pre.credit_date) as credit_date,
        coalesce(post.comp_split_proportion, 1) as split_proportion,
        coalesce(post.year_1_, pre.year_1_) * split_proportion as year_1,
        coalesce(post.year_2_, pre.year_2_) * split_proportion as year_2,
        coalesce(post.year_3_, pre.year_3_) * split_proportion as year_3,
        coalesce(post.year_4_, pre.year_4_) * split_proportion as year_4,
        coalesce(post.year_5_, pre.year_5_) * split_proportion as year_5,
        (year_1 + year_2 + year_3 + year_4 + year_5) as total_commitment_usd,
        coalesce(post.prior_commitment_usd_, pre.prior_commitment_usd_) as prior_commitment_usd,
        (total_commitment_usd - prior_commitment_usd) as incremental_commitment_usd,
        coalesce(post.segment, om.segment, pre.segment) as segment,
        coalesce(post.region, om.region, pre.region) as region,
        coalesce(post.sub_region, om.sub_region, pre.sub_region) as sub_region,
        coalesce(post.credited_owner_team, om.owner_team, pre.credited_owner_team) as credited_owner_team,
        coalesce(om.owner_name, post.credited_owner_name, pre.credited_owner_name) as credited_owner_name,
        coalesce(om.owner_email, post.credited_owner_email, pre.credited_owner_email) as credited_owner_email,
        coalesce(om.owner_manager_sfdc, post.credited_owner_manager, pre.credited_owner_manager) as credited_owner_manager,
        coalesce(post.credited_owner_manager_email_deelhr, pre.credited_owner_manager_email_deelhr) as credited_owner_manager_email_deelhr,
        coalesce(om.credited_owner_job_title, post.credited_owner_job_title, pre.credited_owner_job_title) as credited_owner_job_title,
        coalesce(post.snapshot_date, pre.snapshot_date) as snapshot_date,
        coalesce(post.is_live, pre.is_live) as is_live,
        coalesce(post.is_audit_override, pre.is_audit_override) as is_audit_override,
        null as audit_file_row -- keeping this in so we can track the rows added in the googlesheet e.g. 50:50 splits
    from pre_audit as pre
        left join audit_requests_flow as post
            on
                pre.uid = post.uid
                and post.adjustment_type = 'overwrite'
                and post.split_credit_rank = 1
        left join rpt_credit_owner_meta as om
            on
                post.credited_owner_email = om.owner_email
                and pre.credit_date = om.partition_date
),

google_sheet_overrides as (
    select
        la.uid,
        coalesce(la.is_credited, true) as is_credited,
        null as is_superseding,
        null as is_product_credit_eligible,
        null as is_signed,
        null as is_closed_won,
        null as is_synced,
        null as is_payment_initiated,
        null as has_valid_contract,
        la.crediting_month,
        la.account_id,
        la.organization_id,
        la.company_name,
        la.opportunity_id,
        null as opportunity_stage,
        null as quote_number,
        null as quote_status,
        coalesce(la.prepaid_contract_ids, la.prepaid_contract::string)::string as prepaid_contract_ids,
        la.crediting_owner_type,
        la.credited_owner_id,
        coalesce(la.quote_payment_frequency, la.billing_frequency) as quote_payment_frequency,
        la.quote_agreement_term,
        la.product_name_sfdc,
        null as product_code,
        null as primary_product_code,
        coalesce(la.product_category_comp, la.product) as product_category_comp,
        la.product_credit_type,
        la.is_product_sor,
        null as closed_won_date,
        la.signed_date,
        la.contract_created_at::date as first_contract_created_date,
        la.first_payment_at::date as first_payment_date,
        la.credit_at as credit_date,
        null as split_proportion,
        la.year_1,
        la.year_2,
        la.year_3,
        la.year_4,
        la.year_5,
        null as total_commitment_usd,
        null as prior_commitment_usd,
        null as incremental_commitment_usd,
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        om.owner_name as credited_owner_name,
        om.owner_email as credited_owner_email,
        om.owner_manager_sfdc as credited_owner_manager,
        om.owner_current_manager_email_deelhr as credited_owner_manager_email_deelhr,
        om.credited_owner_job_title,
        current_date as snapshot_date,
        true as is_live,
        true as is_audit_override,
        la.sheet_row as audit_file_row
    from override_mapped_audit_log_bookings as la
        left join rpt_credit_owner_meta as om
            on
                la.credited_owner_id = om.user_id
                and om.partition_date = (case
                    when la.crediting_owner_type = 'CORE' then la.first_payment_at::date
                    when la.crediting_owner_type = 'SPECIALIST' then la.signed_date::date
                end) -- logic here due to first_payment_date only being relevant for core
),

additional_credits as (
    select
        post.unique_key as uid,
        post.is_credited,
        post.is_superseding,
        post.is_product_credit_eligible,
        coalesce(post.is_signed, pre.is_signed) as is_signed,
        coalesce(post.is_closed_won, pre.is_closed_won) as is_closed_won,
        coalesce(post.is_synced, pre.is_synced) as is_synced,
        coalesce(post.is_payment_initiated, pre.is_payment_initiated) as is_payment_initiated,
        coalesce(post.has_valid_contract, pre.has_valid_contract) as has_valid_contract,
        coalesce(post.crediting_month, pre.crediting_month) as crediting_month,
        coalesce(post.account_id, pre.account_id) as account_id,
        coalesce(post.organization_id, pre.organization_id) as organization_id,
        coalesce(post.company_name, pre.company_name) as company_name,
        coalesce(post.opportunity_id, pre.opportunity_id) as opportunity_id,
        coalesce(post.opportunity_stage, pre.opportunity_stage) as opportunity_stage,
        pre.quote_number,
        pre.quote_status,
        pre.prepaid_contract_ids,
        coalesce(post.crediting_owner_type, pre.crediting_owner_type) as crediting_owner_type,
        coalesce(post.credited_owner_id, pre.original_credited_owner_id) as credited_owner_id,
        pre.quote_payment_frequency,
        pre.quote_agreement_term,
        coalesce(post.product_name_sfdc, pre.product_name_sfdc) as product_name_sfdc,
        coalesce(post.product_code, pre.product_code) as product_code,
        coalesce(post.primary_product_code, pre.primary_product_code) as primary_product_code,
        coalesce(post.product_category_comp, pre.product_category_comp) as product_category_comp,
        coalesce(post.product_credit_type, pre.product_credit_type) as product_credit_type,
        coalesce(post.is_product_sor, pre.is_product_sor) as is_product_sor,
        coalesce(post.closed_won_date, pre.closed_won_date) as closed_won_date,
        coalesce(post.signed_date, pre.signed_date) as signed_date,
        pre.first_contract_created_date,
        coalesce(post.first_payment_date, pre.first_payment_date) as first_payment_date,
        coalesce(post.credit_date, pre.credit_date) as credit_date,
        post.comp_split_proportion,
        coalesce(post.year_1_, pre.year_1_) * post.comp_split_proportion as year_1,
        coalesce(post.year_2_, pre.year_2_) * post.comp_split_proportion as year_2,
        coalesce(post.year_3_, pre.year_3_) * post.comp_split_proportion as year_3,
        coalesce(post.year_4_, pre.year_4_) * post.comp_split_proportion as year_4,
        coalesce(post.year_5_, pre.year_5_) * post.comp_split_proportion as year_5,
        (year_1 + year_2 + year_3 + year_4 + year_5) as total_commitment_usd,
        coalesce(post.prior_commitment_usd_, pre.prior_commitment_usd_) as prior_commitment_usd,
        (total_commitment_usd - prior_commitment_usd) as incremental_commitment_usd,
        post.segment,
        post.region,
        post.sub_region,
        post.credited_owner_team,
        post.credited_owner_name,
        post.credited_owner_email,
        post.credited_owner_manager,
        post.credited_owner_manager_email_deelhr,
        post.credited_owner_job_title,
        coalesce(post.snapshot_date, pre.snapshot_date) as snapshot_date,
        post.is_live,
        post.is_audit_override,
        post.audit_file_row
    from audit_requests_flow as post
        left join pre_audit as pre
            on
                post.uid = pre.uid

    where (post.adjustment_type = 'overwrite' and post.split_credit_rank > 1) or (post.adjustment_type = 'addition')
),


unified as (
    select * from audit_flow_adjustments
    union all
    select * from additional_credits
    union all
    select * from google_sheet_overrides
),

final as (
    select
        row_number() over (order by crediting_month, credit_date, opportunity_id, product_name_sfdc, crediting_owner_type, audit_file_row) as id,
        *,
        credit_date as credit_at -- the engineers need this in the front end but we will remove this when they move the dates over
    from unified
    where (
        credit_date >= '2024-06-01' -- Show only June forward
        or credit_date is null
    )
)

select * from final
