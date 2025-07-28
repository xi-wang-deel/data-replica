-- int_salesforce_cases

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
  )
}}

with cases as (
    select * from {{ ref('stg_salesforce_deel__cases') }}
),

record_types as (
    select * from {{ ref('stg_salesforce_deel__record_types') }}
    where record_type_sobject_type = 'case'
),

user_history as (
    select * from {{ ref('int_salesforce_users_daily') }}
),

final as (
    select
        c.*,
        rt.record_type as case_record_type,
        uh.role_group as case_owner_role_group,
        case
            when
                rt.record_type = 'prospect opportunity evidence'
                and (c.is_evidence_approved = true or c.case_status = 'approved')
                and uh.role_group = 'SDR'
                then 'SDR'
            when
                rt.record_type = 'partner re-attribution'
                and c.case_status = 'approved'
                and uh.role_group = 'Partner'
                then 'Partner'
        end as qsc_reattribution_case
    from
        cases as c
        left join record_types as rt
            on
                c.case_record_type_id = rt.record_type_id
        -- get user role by the time of case creation
        left join user_history as uh
            on
                c.case_owner_id = uh.user_id
                and c.created_at::date = uh.partition_date
)

select * from final
