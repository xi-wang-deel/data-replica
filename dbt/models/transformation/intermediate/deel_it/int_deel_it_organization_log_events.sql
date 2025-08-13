-- int_deel_it_organization_log_events

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with events as (

    select
        id,
        created_at,
        coalesce(auditable_model_id, model_id, modelv2_id) as organization_id,
        status
    from {{ ref('stg_deel_it_public__audit_logs') }}
    where table_name = 'organizations'

),

pre_uuid_org_id_map as (

    select
        cast(id_deprecated as string) as id_deprecated,
        id
    from {{ ref('stg_deel_it_public__organizations') }}

),

final as (

    select
        events.id,
        events.created_at,
        coalesce(
            pre_uuid_org_id_map.id,
            events.organization_id
        ) as organization_id,
        events.status
    from events
        left join pre_uuid_org_id_map
            on events.organization_id = pre_uuid_org_id_map.id_deprecated

)

select * from final
