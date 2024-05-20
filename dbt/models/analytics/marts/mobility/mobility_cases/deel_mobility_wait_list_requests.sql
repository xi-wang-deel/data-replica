-- deel_mobility_wait_list_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        vw.visa_wait_list_request_id,
        p.profile_id as requestor_profile_id,
        p.first_name as requestor_first_name,
        p.last_name as requestor_last_name,
        p.profile_type as requestor_type,
        vw.email as recipient_email,
        vw.first_name as recipient_first_name,
        vw.last_name as recipient_last_name,
        vw.nationality as recipient_nationality,
        vw.work_country as recipient_work_country,
        vw.start_date as recipient_start_date,
        vw.created_at,
        vw.updated_at
    from
        {{ ref("stg_deel_mobility__visa_wait_list_requests") }} as vw
        left join
            {{ ref("dim_profile") }} as p
                on p.profile_id = vw.profile_id
    where vw.visa_wait_list_request_id != 'clg2lb6lp02brln01vaj2wb38'
)

select *
from final
