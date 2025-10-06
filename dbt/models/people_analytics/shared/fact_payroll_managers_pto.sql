-- fact_payroll_managers_pto.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}



with work_emails as (
    select
        worker_id,
        work_email
    from
        {{ source('ddd_people', 'dim_workers_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['o.recipient_worker_id', 'pto_start_date']) }} as unique_key,
        o.preferred_name,
        we.work_email,
        o.department,
        o.time_off_category,
        o.amount as requested_days,
        o.pto_start_date,
        o.pto_end_date
    from
        {{ ref('im_time_off') }} as o
        inner join work_emails as we
            on o.recipient_worker_id = we.worker_id
    where
        o.pto_status in ('USED', 'ONGOING')
        and o.approval_status = 'APPROVED'
        and o.department ilike '%payroll%'
        and o.is_last_approval
    qualify row_number() over (partition by we.work_email, o.pto_start_date order by o.last_updated_at desc) = 1 
    -- there are some requests made for the same start date, when the worker changes the amount of requested days, for example
    -- this qualify makes sure to get only the last one approved
)

select * from final
