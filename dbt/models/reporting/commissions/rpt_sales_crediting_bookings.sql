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

post_cancelled_deals as ( -- Gets a list of the delas credited in past months that now are cancelled
    select
        * exclude (crediting_month, is_credited, year_1, year_2, year_3, year_4, year_5),
        to_varchar((select max(credit_at) from sales_crediting_bookings_frozen) + interval '1 month', 'yyyy-MM') as crediting_month,
        true as is_credited,
        year_1 * -1 as year_1,
        year_2 * -1 as year_2,
        year_3 * -1 as year_3,
        year_4 * -1 as year_4,
        year_5 * -1 as year_5
    from rpt_sales_crediting_bookings_original
    where
        not has_valid_contract
        and not is_superseded
        and credit_at >= '2024-06-01'
        and opportunity_id in (select distinct opportunity_id from sales_crediting_bookings_frozen where is_credited)
),

sales_crediting_bookings_live as ( -- Unifies original table with cancelled contracts

    select
        * exclude (crediting_month, is_credited, year_1, year_2, year_3, year_4, year_5),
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
        credit_at,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        total_commitment_usd,
        prior_commitment_usd,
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
        credit_at,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        total_commitment_usd,
        prior_commitment_usd,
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
    where crediting_month not in (select distinct crediting_month from sales_crediting_bookings_frozen)
),

pre_audit as (
    select
        *,
        false as is_audit_override,
        null as audit_file_row
    from sales_crediting_bookings
),

audit_overrides as (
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
        la.credit_at,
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


unified as (
    select * from pre_audit
    union all
    select * from audit_overrides
),

final as (
    select
        row_number() over (order by crediting_month, credit_at, opportunity_id, product_name_sfdc, crediting_owner_type, audit_file_row) as id,
        *
    from unified
    where (
        credit_at >= '2024-06-01' -- Show only June forward
        or credit_at is null
    )
)

select * from final
