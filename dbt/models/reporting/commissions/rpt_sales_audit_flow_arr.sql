-- rpt_sales_audit_flow_arr.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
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

deduped_owner_meta as ( -- Deduplicates Owner meta mapping to email level
    select *
    from {{ ref('rpt_credit_owner_meta_daily') }}
    qualify row_number() over (partition by partition_date, owner_email order by credited_owner_job_title, user_id) = 1
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['pd.uid', 'pd.topic', 'pd.request_created_at', 'pd.organization_id']) }} as unique_key,
        pd.uid,
        pd.topic,
        pd.request_created_at,
        pd.adjustment_type,
        pd.organization_id,
        do.account_id,
        coalesce(do.account_name, do.name) as company_name,
        pd.credited_owner_email,
        om.user_id as credited_owner_id,
        om.crediting_role,
        pd.credited_arr,
        pd.credited_arr / 12 as credited_mrr,
        -- the following will be null for overwrites
        pd.crediting_value_rule,
        case
            when pd.crediting_value_rule like 'eor%' then 'eor'
            when pd.crediting_value_rule like 'gp_%' then 'gp'
            when pd.crediting_value_rule like any ('contractor%', 'premium') then 'contractor'
            when pd.crediting_value_rule like 'shield_%' then 'shield'
            else 'organization'
        end as contract_category,
        to_date('2024-08-31') as credit_at,
        '2024-08' as crediting_month,
        case
            when pd.crediting_status = 'new' then 'New'
            when pd.crediting_status = 'expansion' then 'Expansion'
        end as credit_status,
        coalesce((ad.ae_territory_designation is null or ad.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        coalesce(om.owner_manager_sfdc, hr.manager_name) as credited_owner_manager,
        coalesce(om.owner_name, hr.worker_name) as credited_owner_name,
        coalesce(om.owner_current_manager_email_deelhr, hr.manager_email) as credited_owner_current_manager_email_deelhr,
        coalesce(om.credited_owner_job_title, 'Not Defined') as credited_owner_job_title,
        true as is_audit_override
    from {{ ref('int_my_sales_audit_requests') }} as pd

        left join {{ ref('dim_organization') }} as do
            on pd.organization_id = do.organization_id

        left join {{ ref('rpt_account_attribution_daily') }} as ad
            on
                do.account_id = ad.account_id
                and credit_at = ad.date

        left join deduped_owner_meta as om
            on
                pd.credited_owner_email = om.owner_email
                and credit_at = om.partition_date

        left join deelhr_static as hr
            on pd.credited_owner_email = hr.work_email

    where pd.topic = 'ARR'
)

select * from final
