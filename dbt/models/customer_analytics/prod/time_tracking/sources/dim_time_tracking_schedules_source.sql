-- dim_time_tracking_schedules_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_time_tracking',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with schedules as (


    select distinct
        ttc.contract_oid as contract_id,
        c.organization_uuid as organization_id,
        c.worker_status,
        c.status as contract_status,
        s.name as schedule_name,
        s.work_hours_per_week,
        s.daily_break_hours,
        sd.day_of_week,
        sd.start_time,
        sd.end_time,
        sd.work_hours
    from {{ ref('stg_deel_time_tracking_stream__contracts') }} as ttc
        inner join {{ source('ddd_people', 'dim_worker_contracts_source') }} as c
            on ttc.contract_oid = c.contract_oid
        inner join {{ ref('stg_deel_time_tracking_stream__schedules') }} as s
            on ttc.schedule_id = s.schedule_id
        left join {{ ref('stg_deel_time_tracking__schedule_days') }} as sd -- todo: replace with stream model (once source is available)
            on s.schedule_id = sd.schedule_id

),

final as (

    select
        contract_id,
        organization_id,
        worker_status,
        contract_status,
        schedule_name,
        work_hours_per_week,
        daily_break_hours,
        object_agg(
            day_of_week::string,
            object_construct(
                'start_time', start_time::string,
                'end_time', end_time::string,
                'work_hours', work_hours::string
            )
        ) as schedule_details
    from schedules
    group by all

)

select *
from final
where organization_id is not null
