-- int_deel_it_item_logs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with events as (

    select
        created_at,
        coalesce(model_id, auditable_model_id) as item_id,
        grade
    from {{ ref('stg_deel_it_public__audit_logs') }}
    where
        table_name = 'items'
        and auditable_model_id != 0

),

item_map as (

    select
        cast(id_deprecated as string) as id_deprecated,
        id
    from {{ ref('stg_deel_it_public__items') }}

),

mapped_events as (

    select
        events.created_at,
        events.grade,
        coalesce(
            item_map.id,
            events.item_id
        ) as item_id
    from events
        left join item_map
            on events.item_id = item_map.id_deprecated

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'item_id',
            'grade',
            'created_at'
        ]) }} as unique_key,
        created_at,
        grade,
        item_id
    from mapped_events

)

select * from final
