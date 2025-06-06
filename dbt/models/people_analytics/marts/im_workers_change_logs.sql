-- im_workers_change_logs
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

-- Get all managers changes
with manager_changes as (
    select
        worker_id,
        deel_people_id,
        'Relation Type' as category,
        'Manager' as field_name,
        from_manager as old_value,
        to_manager as new_value,
        change_date as changed_at,
        date_trunc(month, change_date) as changed_month,
        manager_order as attribution_order -- considering that the first value isn't a change, but rather the first attribution
    from
        {{ ref('fact_manager_change_logs') }}
),

-- Get all departments changes
department_changes as (
    select
        worker_id,
        deel_people_id,
        'Organization Structure' as category,
        changed_field as field_name,
        from_department as old_value,
        to_department as new_value,
        change_date as changed_at,
        date_trunc(month, change_date) as changed_month,
        change_order as attribution_order -- considering that the first value isn't a change, but rather the first attribution
    from
        {{ ref('fact_department_change_logs') }}
    where
        old_value != new_value -- this is necessary because the Department Top Level is being wrong entered in the system, something like R&D - Product. So, if someone went from R&D - Product to R&D - IT, it is still R&D, so no real change
),

fact_changes as (
    select
        d.worker_id,
        s.deel_people_id,
        s.category,
        s.field_name,
        s.old_value,
        s.new_value,
        s.changed_at,
        s.month as changed_month,
        row_number() over (partition by s.deel_people_id, s.field_name order by s.changed_at asc) as attribution_order
    from
        {{ ref('fact_worker_change_logs_source') }} as s
        left join {{ ref('dim_workers_source') }} as d
            on s.deel_people_id = d.deel_people_id
    where
        s.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
        and d.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
        and s.field_name not in ( -- these fields will come from the department and manager snapshot tables
            'Organization Structure',
            'Team',
            'Relation Type'
        )
),

unioned_changes as (
    select
        worker_id,
        deel_people_id,
        category,
        field_name,
        old_value,
        new_value,
        changed_at,
        changed_month,
        attribution_order
    from manager_changes

    union all

    select
        worker_id,
        deel_people_id,
        category,
        field_name,
        old_value,
        new_value,
        changed_at,
        changed_month,
        attribution_order
    from department_changes

    union all

    select
        worker_id,
        deel_people_id,
        category,
        field_name,
        old_value,
        new_value,
        changed_at,
        changed_month,
        attribution_order
    from fact_changes
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['u.worker_id', 'u.category', 'u.field_name', 'u.attribution_order'] ) }} as unique_key,
        u.*,
        coalesce(coalesce(hc.actual_end_date, hc.termination_end_date) < u.changed_at, false) as was_changed_after_termination
    from unioned_changes as u
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
            on u.worker_id = hc.worker_id
)

select * from final
