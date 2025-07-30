-- stg_deel_public__country_assignments.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with country_snapshot as (
    select
        snapshot.*,
        (raw.id is null) as is_row_deleted,
        (is_row_deleted or snapshot.fivetran_deleted) as combined_deleted_flag,
        row_number() over (partition by snapshot.country_role_profile_unique_key order by snapshot.dbt_valid_from asc) as rank_valid_from --rank to later flag cases deleted before the macro existed
    from {{ ref('deel_public__base_country_assignments_snapshot') }} as snapshot

    -- fix to flag rows where the data no longer exists in raw. This only affects two rows with country_assignment_id in ('22230', '22240')
    -- raised here https://letsdeel.slack.com/archives/C06BXR86VJ7/p1753849705324329
        left join {{ source('deel_public', 'country_assignments') }} as raw
            on
                snapshot.id = raw.id
                and snapshot.admin_profile_id = raw.admin_profile_id
                and snapshot.assignment_id = raw.assignment_id
                and snapshot.country = raw.country
),

final as (
    select

        -- Primary key
        country_role_profile_unique_key,
        {{ dbt_utils.generate_surrogate_key(['id', 'dbt_valid_to']) }} as pk,

        -- IDs
        id as country_assignment_id,
        assignment_id,
        admin_profile_id,

        -- Strings
        country as country_code,

        -- Numerics
        row_number()
            over (partition by country_role_profile_unique_key order by dbt_valid_from desc)
            as country_role_profile_order_desc,

        -- Booleans
        (not combined_deleted_flag) as is_country_profile_assignment_active,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        iff(rank_valid_from = 1, created_at, dbt_valid_from) as valid_from, -- to cover cases when the record was deleted before macro or new cases when the dbt_valid_from captures the following day
        iff(combined_deleted_flag = true and dbt_valid_to is null, fivetran_synced, dbt_valid_to) as valid_to -- to cover cases when the record was deleted before macro

        -- Semi-structured data

    from country_snapshot
)

select *
from final
