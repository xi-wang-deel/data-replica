-- int_webhooks_unioned

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['daily']
  )
}}

with unioned as (

    select
        *,
        'old' as source
    from {{ ref('stg_deel_oauth2__webhooks') }}  -- old table
    union all
    select
        *,
        'new' as source
    from {{ ref('stg_deel_integrations__oauth2_webhooks') }}  -- new table

),

final as (

    select
        webhook_id,
        organization_id,
        webhook_status,
        webhook_name,
        api_version,
        webhook_type,
        webhook_url,
        webhook_events,
        webhook_description,
        version_number,
        is_internal,
        is_hidden,
        is_current_version,
        is_deleted,
        created_at,
        updated_at,
        valid_from,
        valid_to
    from unioned
    qualify case
        when is_current_version = false then 1 -- Keep all rows where is_current_version = false for the history
        else row_number() over (partition by webhook_id order by case when source = 'new' then 1 else 2 end)
    end = 1  -- Keep row from new table first

)

select *
from final
