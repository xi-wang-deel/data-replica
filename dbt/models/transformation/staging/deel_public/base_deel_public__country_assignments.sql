-- base_deel_public__country_assignments.sql

{{
    config(
        materialized = 'table',
        schema = 'deel_public',
        tags = ['bi_daily']
    )
}}

/*
    Base model created to aggregate data on an country x assignment_id x assignee level.
    This is required because the way that the raw data is configured means that each time an assignment (or country even?) is updated, the previous records are deleted and then re-added with a new ID.
    This resets all created_at timestamps and makes it hard to know how long an assignment has been active.
    This model aims to fix this by taking for each unique country x assignment_id x assignee:
    - first time it was created
    - last time it was updated
    - the value of fivetran_deleted at the most recent row (ie. whether its currently deleted or not)
    - last time _fivetran_synced was updated
 */

with final as (
    select
        -- PLEASE DOUBLE CHECK WITH HANNAH BEFORE MAKING CHANGES TO THIS UNIQUE KEY AS IT IMPACTS THE SNAPSHOT DOWNSTREAM
        {{ dbt_utils.generate_surrogate_key(['country', 'assignment_id', 'admin_profile_id']) }} as country_role_profile_unique_key,
        max_by(id, created_at) as id,
        country,
        assignment_id,
        admin_profile_id,
        min(created_at) as created_at,
        max(updated_at) as updated_at,
        max_by(_fivetran_deleted, created_at) as fivetran_deleted,
        max(_fivetran_synced) as fivetran_synced
    from
        {{ source('deel_public', 'country_assignments') }}

    group by all
)

select * from final
