{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_06') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_07') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_08') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_09') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_10') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_11') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2022_12') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_01') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_02') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_03') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_04') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_05') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_06') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_07') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_08') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_09') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_10') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_11') }}

union all

select
    id as email_id,
    created_at as email_created_at,
    to_address as email_address,
    template_id as email_template_name,
    subject as email_subject,
    data as email_data,
    other_recipients,
    updated_at as email_updated_at,
    _fivetran_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'sent_mails_p2023_12') }}
