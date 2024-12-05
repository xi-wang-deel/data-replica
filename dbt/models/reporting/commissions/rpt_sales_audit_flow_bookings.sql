-- rpt_sales_audit_flow_bookings.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

with deelhr_static as ( -- CTE to get Deel workers name, email and manager ifnormation
    select distinct
        hp.work_email,
        manager_information.work_email as manager_email,
        hps.job_title,
        hp.first_name || ' ' || hp.last_name as worker_name,
        manager_information.first_name || ' ' || manager_information.last_name as manager_name
    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        inner join {{ ref('stg_deel_public__hris_profiles') }} as manager_information
            on hps.direct_manager_id = manager_information.hris_profile_id
    where
        hp.organization_id = 3536
        and hp.work_email is not null
    qualify row_number() over (partition by hp.work_email order by hp.created_at desc) = 1
),

salesforce_products as (
    select *
    from {{ ref('stg_salesforce_deel__product_info') }}
    qualify row_number() over (partition by product_name order by product_created_at asc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ad.uid','ad.request_created_at', 'ad.organization_id', 'credited_owner_email']) }} as unique_key,
        ad.uid,
        ad.adjustment_type,
        ad.request_created_at,
        ad.split_credit_rank,
        coalesce(ad.is_credited, true)::boolean as is_credited,
        false as is_superseding,
        true as is_product_credit_eligible,
        null as is_signed,
        (so.stage_name = 'Closed Won') as is_closed_won,
        null as is_synced,
        null as is_payment_initiated,
        null as has_valid_contract,
        so.opportunity_owner_id,
        case
            when om.user_id = so.opportunity_owner_id then 'CORE'
            when
                om.user_id = so.global_payroll_solution_engineer_user_id then 'SPECIALIST'
            when om.user_id = so.global_payroll_account_owner_id then 'SPECIALIST'
            when om.user_id = so.peo_solutions_consultant_id then 'SPECIALIST'
            when om.user_id = so.opportunity_hr_solutions_consultant_id then 'SPECIALIST'
        end as crediting_owner_type,
        coalesce(
            ad.crediting_month,
            to_varchar(
                case
                    when not is_credited and crediting_owner_type = 'CORE'
                        then greatest_ignore_nulls(ad.signed_date, ad.first_payment_date)
                    when crediting_owner_type = 'CORE'
                        then ad.first_payment_date
                    when crediting_owner_type = 'SPECIALIST'
                        then coalesce(ad.signed_date, current_date)
                    else ad.first_payment_date
                end,
                'yyyy-MM'
            )
        ) as crediting_month, --keeping in same varchar format for now due to the 'frozen' daily data
        do.account_id,
        ad.organization_id,
        coalesce(do.account_name, do.name) as company_name,
        ad.opportunity_id,
        so.stage_name as opportunity_stage,
        null as quote_number,
        null as quote_status,
        null as prepaid_contract_ids,
        om.user_id as credited_owner_id,
        null as quote_payment_frequency,
        null as quote_agreement_term,
        ad.product_name_sfdc,
        p.product_code,
        pcm.product_category_comp,
        pcm.primary_product_code,
        ad.product_credit_type,
        pcm.is_product_sor,
        so.closed_won_date,
        ad.signed_date,
        null as first_contract_created_date,
        ad.first_payment_date,
        least_ignore_nulls(ad.first_payment_date, ad.signed_date) as owner_meta_date,-- Used to avoid null dates for the owner meta table join
        case
            when crediting_owner_type = 'CORE' then ad.first_payment_date
            when crediting_owner_type = 'SPECIALIST' then ad.signed_date
            else ad.first_payment_date
        end as credit_date,
        coalesce(try_to_double(replace(replace(ad.year_1, '$', ''), ',', '.')), 0) as year_1_,
        coalesce(try_to_double(replace(replace(ad.year_2, '$', ''), ',', '.')), 0) as year_2_,
        coalesce(try_to_double(replace(replace(ad.year_3, '$', ''), ',', '.')), 0) as year_3_,
        coalesce(try_to_double(replace(replace(ad.year_4, '$', ''), ',', '.')), 0) as year_4_,
        coalesce(try_to_double(replace(replace(ad.year_5, '$', ''), ',', '.')), 0) as year_5_,
        (year_1_ + year_2_ + year_3_ + year_4_ + year_5_) as total_commitment_usd_,
        null as prior_commitment_usd_,
        null as incremental_commitment_usd,
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        coalesce(om.owner_name, hr.worker_name) as credited_owner_name,
        ad.credited_owner_email,
        coalesce(om.owner_manager_sfdc, hr.manager_name) as credited_owner_manager,
        coalesce(om.owner_current_manager_email_deelhr, hr.manager_email) as credited_owner_manager_email_deelhr,
        coalesce(om.credited_owner_job_title, 'Not Defined') as credited_owner_job_title,
        current_date as snapshot_date,
        true as is_live,
        true as is_audit_override,
        null as audit_file_row,
        coalesce(ad.split_proportion, 1) as comp_split_proportion


    from {{ ref('int_my_sales_audit_requests') }} as ad
        left join {{ ref('dim_organization') }} as do
            on ad.organization_id = do.organization_id

        left join {{ ref('rpt_credit_owner_meta_daily') }} as om
            on
                ad.credited_owner_email = om.owner_email
                and owner_meta_date = om.partition_date

        left join deelhr_static as hr
            on ad.credited_owner_email = hr.work_email

        left join salesforce_products as p -- needed to match the selection chosen in the front end with the product code
            on ad.product_name_sfdc = p.product_name

        left join {{ ref('business_units_product_code_mapping') }} as pcm
            on p.product_code = pcm.domain_product_name

        left join {{ ref('salesforce_opportunities') }} as so
            on ad.opportunity_id = so.opportunity_id

    where lower(ad.topic) = 'bookings'
)

select * from final
