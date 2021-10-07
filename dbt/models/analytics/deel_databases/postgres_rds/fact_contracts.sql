{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select
    contract_id,
    client_profile_id,
    contractor_profile_id,
    creator_profile_id,
    case when client_signed_at is not null and contractor_signed_at is not null then datediff('day', created_at, greatest(client_signed_at, contractor_signed_at)) else null end as time_to_countersign,
    case when contract_type in ('payg_milestones') then 'milestone'
         when contract_type in ('ongoing_time_based') then 'fixed'
         when contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
         when contract_type in ('eor') then 'eor'
         else 'other' end as contract_type_group,
    "STATUS" as "status",
    created_at as created_at,
    updated_at as updated_at,
    deleted_at as deleted_at,
    effective_date as effective_date,
    client_signed_at as client_signed_at,
    contractor_signed_at as contractor_signed_at,
    completion_date as completion_date,
    _fivetran_synced,
    _fivetran_deleted
from
     {{active_snapshot('contract_snapshot')}}