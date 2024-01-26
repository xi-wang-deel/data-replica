{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_06') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_07') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_08') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_09') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_10') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_11') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2022_12') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_01') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_02') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_03') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_04') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_05') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_06') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_07') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_08') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_09') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_10') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_11') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2023_12') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2024_01') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2024_02') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2024_03') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2024_04') }}

union all

select
    id as event_id,
    created_at as event_created_at,
    type as event_type,
    event_count,
    data as event_data,
    mail_id as email_id,
    mail_timestamp as email_timestamp,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'events_p2024_05') }}
