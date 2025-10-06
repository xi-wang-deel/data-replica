-- stg_deel_public__admin_profile_entities.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with entities_snapshot as (
    select
        snapshot.*,
        (raw.id is null) as is_row_deleted,
        -- a new surrogate key has to be generated here in order to group all rows together before and after the impact in this PR https://github.com/letsdeel/data/pull/15554/files
        {{ dbt_utils.generate_surrogate_key(['snapshot.legal_entity_id', 'snapshot.assignment_id', 'snapshot.admin_profile_id', 'snapshot.type']) }}
            as entity_role_profile_type_unique_key,
        {{ dbt_utils.generate_surrogate_key([
            'snapshot.legal_entity_id', 'snapshot.admin_profile_id', 'snapshot.assignment_id', 'snapshot.type', 'snapshot.created_at', 'snapshot.updated_at', 'snapshot.fivetran_deleted'
        ]) }} as deduplication_key, -- used to deduplicate rows caused by the PR linked above
        row_number() over (partition by entity_role_profile_type_unique_key order by snapshot.dbt_valid_from asc) as rank_valid_from, --rank to later flag cases deleted before the macro existed
        -- check if the unique key in the snapshot is what it should be. If they are not the same then this record was created before the unique key update
        entity_role_profile_type_unique_key != snapshot.entity_role_profile_unique_key as is_affected_by_duplication,
        -- if the row was affected by the duplication, and therefore has a dbt_valid_to value set to '2025-07-31 03:15:27', revert this to null so that we take the fivetran_synced value later
        iff(is_affected_by_duplication and date_trunc(second, snapshot.dbt_valid_to) = '2025-07-31 03:15:27', null, snapshot.dbt_valid_to)
            as dbt_valid_to_remove_duplication_issue
    from {{ ref('deel_public__base_admin_profile_entities_snapshot') }} as snapshot
    -- temp fix to flag rows where the data no longer exists in raw and is not deleted the standard way (flagged by fivetran_deleted)
    -- the problem is that it creates multiple entries in the snapshot model without deactivating the previous ones
    -- raised here https://letsdeel.slack.com/archives/C06BXR86VJ7/p1753849705324329
        left join {{ source('deel_public', 'admin_profile_entities') }} as raw
            on
                snapshot.id = raw.id
                and snapshot.admin_profile_id = raw.admin_profile_id
                and snapshot.assignment_id = raw.assignment_id
                and snapshot.legal_entity_id = raw.legal_entity_id
                and snapshot.type = raw.type
),

deduplicate_data as (
    /*
     This CTE is required due to a change in the entity_role_profile_unique_key in base_deel_public__admin_profile_entities.
     Because this field was used as a unique key in the downstream snapshot, all rows were duplicated after the change.
     In order to fix this, I created a deduplication key and I'm taking the min valid from date and the max valid to date
     Slack discussion of the initial issue here: https://letsdeel.slack.com/archives/C06BXR86VJ7/p1740358386687809
     and the solution here: https://letsdeel.slack.com/archives/C06BXR86VJ7/p1740520709506249?thread_ts=1740460064.307959&cid=C06BXR86VJ7
     */
    select

        deduplication_key,
        entity_role_profile_type_unique_key as entity_role_profile_unique_key,
        id,
        legal_entity_id,
        admin_profile_id,
        assignment_id,
        type,
        (is_row_deleted or fivetran_deleted) as combined_deleted_flag,
        created_at,
        updated_at,
        min(iff(rank_valid_from = 1, created_at, dbt_valid_from)) as valid_from, -- to cover cases when the record was deleted before macro or new cases when the dbt_valid_from captures the following day
        max(iff(combined_deleted_flag = true and dbt_valid_to_remove_duplication_issue is null, fivetran_synced, dbt_valid_to_remove_duplication_issue)) as valid_to -- to cover cases when the record was deleted before macro

    from entities_snapshot

    group by all
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['id', 'valid_to']) }} as pk,

        -- IDs
        entity_role_profile_unique_key,
        id as entity_assignment_id,
        legal_entity_id,
        admin_profile_id,
        assignment_id,

        -- Strings
        type as entity_assignment_type,

        -- Numerics
        row_number() over (partition by entity_role_profile_unique_key order by valid_from desc) as entity_role_profile_order_desc,

        -- Booleans
        (not combined_deleted_flag) as is_entity_profile_assignment_active,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        valid_from,
        valid_to

        -- Semi-structured data

    from deduplicate_data
)

select *
from final
