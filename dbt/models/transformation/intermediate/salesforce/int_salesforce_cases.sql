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

cases_mapped_users as (
    select
        c.*,
        -- role of the creator at the time of creation
        max_by(uh.role_group, uh.partition_date) as case_owner_role_group
    from
        cases as c
        -- get user role by the time of case creation
        left join user_history as uh
            on
                c.case_owner_id = uh.user_id
                and c.created_at::date >= uh.partition_date
    group by all
),

final as (
    select
        cmu.*,
        rt.record_type as case_record_type,
        case
            when
                rt.record_type = 'prospect opportunity evidence'
                and (cmu.is_evidence_approved = true or cmu.case_status = 'approved')
                and cmu.case_owner_role_group = 'SDR'
                then 'SDR'
            when
                rt.record_type = 'partner re-attribution'
                and cmu.case_status = 'approved'
                and cmu.case_owner_role_group = 'Partner'
                then 'Partner'
        end as qsc_reattribution_case
    from
        cases_mapped_users as cmu
        left join record_types as rt
            on
                cmu.case_record_type_id = rt.record_type_id
)

select * from final
