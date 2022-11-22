{{ config(
    materialized = "view",
    schema = "deel_accounting",
    tags = ["hourly", "transform"]
) }}

with hr_int_history as (
    select *
    from {{ ref('stg_hr__integrations') }}
),

acc_int_history as (
    select *
    from {{ ref('stg_accounting__integrations') }}
),

profile_organization as (
    select *
    from {{ ref('base_profile_organization_mapping') }}
),

-- some org_ids were missing in the source table due to migration on postgres
acc_int_history_enriched as (
    select
        acc_int_history.*,
        coalesce(
            acc_int_history.organization_id,
            profile_organization.organization_id
        ) as organization_id_enriched
    from acc_int_history
    left join profile_organization
        on acc_int_history.creator_profile_id = profile_organization.profile_id
),

int_union as (
    select
        integration_id,
        creator_profile_id,
        organization_id,
        type,
        status,
        category,
        created_at,
        updated_at,
        deleted_at
    from hr_int_history
    union
    select
        integration_id,
        creator_profile_id,
        organization_id_enriched as organization_id,
        type,
        status,
        category,
        created_at,
        updated_at,
        deleted_at
    from acc_int_history_enriched
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.surrogate_key(['integration_id', 'type']) }} as surrogate_key,

        -- Foreign Keys
        integration_id,
        creator_profile_id,
        organization_id,

        -- Strings
        type,
        status,
        category,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at
    from int_union
)

select *
from final
