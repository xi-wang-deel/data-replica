-- rpt_sales_audit_flow_arr.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly'],
    enabled = false
) }}

with
deelhr_static as ( -- CTE to get Deel workers name, email and manager ifnormation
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

distinct_cred_value_rules as ( -- we have multiple revenue_stream_ids for one crediting_value_rule. Here we just need to have 1 value to show on the audit so can take the max
    select
        crediting_value_rule,
        contract_category,
        max(revenue_stream_id) as revenue_stream_id
    from {{ ref('crediting_value_rev_streams') }}
    group by all
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['ar.uid', 'ar.credited_owner_email', 'ar.request_created_at', 'ar.organization_id']) }} as unique_key,
        ar.uid,
        ar.topic,
        ar.request_created_at,
        ar.adjustment_type,
        ar.split_credit_rank,
        case
            when ar.request_created_at <= '2024-09-20' then to_date('2024-08-31') --removing techdebt of hardcoded date due to the date not being previosuly available in the UI
            else pre_audit.credit_at::date
        end as credit_date,
        coalesce(
            ar.crediting_month,
            to_varchar(credit_date, 'yyyy-MM')
        ) as crediting_month, --keeping in same varchar format for now due to the 'frozen' daily data
        do.account_id,
        coalesce(do.account_name, do.name) as company_name,
        om.user_id as credited_owner_id,
        ar.organization_id,
        null as contract_id,
        rs.contract_category,
        ar.crediting_value_rule,
        rs.revenue_stream_id,
        do.crediting_window_start,
        do.crediting_window_end,
        ar.credited_arr,
        ar.credited_arr / 12 as credited_mrr,
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        coalesce(om.owner_name, hr.worker_name) as credited_owner_name,
        ar.credited_owner_email,
        coalesce(om.owner_manager_sfdc, hr.manager_name) as credited_owner_manager,
        coalesce(om.owner_current_manager_email_deelhr, hr.manager_email) as credited_owner_current_manager_email_deelhr,
        om.crediting_role,
        coalesce(om.credited_owner_job_title, 'Not Defined') as credited_owner_job_title,
        case
            when ar.crediting_status = 'new' then 'New'
            when ar.crediting_status = 'expansion' then 'Expansion'
        end as credit_status,
        coalesce((ad.ae_territory_designation is null or ad.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        current_date as snapshot_date,
        true as is_live,
        true as is_admin_synced,
        false as is_window_exception,
        null as requested_exception_days,
        true as is_audit_override,
        null as audit_file_row,
        true as is_credit_status_due,
        ar.is_credited::boolean as is_credited,
        coalesce(ar.split_proportion, 1) as comp_split_proportion
    from {{ ref('int_my_sales_audit_requests') }} as ar

        left join {{ ref('rpt_sales_crediting_arr_original') }} as pre_audit
            on ar.uid = pre_audit.uid

        left join {{ ref('dim_organization') }} as do
            on ar.organization_id = do.organization_id

        left join {{ ref('rpt_account_attribution_daily') }} as ad
            on
                do.account_id = ad.account_id
                and credit_date = ad.date

        left join {{ ref('rpt_credit_owner_meta_daily') }} as om
            on
                ar.credited_owner_email = om.owner_email
                and credit_date = om.partition_date

        left join deelhr_static as hr
            on ar.credited_owner_email = hr.work_email

        left join distinct_cred_value_rules as rs
            on ar.crediting_value_rule = rs.crediting_value_rule

    where ar.topic = 'ARR'
)

select * from final
