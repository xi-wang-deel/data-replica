{{ config(
    materialized = 'table',
    schema = 'vitally'
) }}

with notes_casted as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted
    from {{ ref('vitally_api_notes_active_or_archived') }}
),

note_traits as (
    select
        note_id,
        traits_casted
    from notes_casted
)

select distinct f.key as key_column
from
    note_traits,
    lateral flatten(input => traits_casted) as f
