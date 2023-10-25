-- stg_deel_accounting__integrations.sql

{{ config(
    materialized = 'table',
    schema = 'deel_accounting',
    tags = ['hourly']
) }}

-- Todo: address snapshot join in staging - for now materialize as a table

with integration_activation as ( -- CTE for grabbing the first timestamp where an integration was updated to ready status (historical data present since 2022-11-21)
    select
        accounting_integration_id,
        updated_at as activated_at
    from {{ ref('deel_accounting__integrations_snapshot') }}
    where status = 'ready'
    qualify rank() over (partition by accounting_integration_id order by dbt_valid_from asc) = 1
),

final as (
    select
        -- IDs
        i.id::text as integration_id,
        -- reference is deprecated
        coalesce(i.creatorreference, i.reference) as creator_profile_id,
        i.organizationreference as organization_id,
        i.legalentityreference as legal_entity_id,

        -- Strings
        i.type,
        i.status,
        'bookkeeping' as category,

        -- Timestamps
        i.createdat as created_at,
        i.updatedat as updated_at,
        iff(i._fivetran_deleted = true, coalesce(i.deletedat, i._fivetran_synced), null) as deleted_at,
        ia.activated_at

    from
        {{ source('deel_accounting', 'integrations') }} as i
        left join integration_activation as ia
            on i.id::text = ia.accounting_integration_id::text
    -- excluding wrong prod data
    where creator_profile_id not in ('PENDING_OAUTH2_CREATION_FLOW', 'INTERNAL')
)

select *
from final
