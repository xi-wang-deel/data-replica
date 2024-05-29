--base_zendesk_support_deel__tickets_field_history.sql

{{ config(
    materialized = 'incremental',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    unique_key = 'tickets_field_history_unique_id',
    on_schema_change = 'sync_all_columns',
    incremental_strategy = 'delete+insert'
) }}

with ticket_field_history as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_field_history') }}

    {% if is_incremental() %}
    -- this filter will only be applied on an incremental run
    -- (uses >= to include records arriving later on the same day as the last run of this model)
        where updated >= (select dateadd(day, -7, max(field_updated_at)) from {{ this }})

    {% endif %}
),

custom_fields as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_custom_fields') }}
),

field_options as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_field_option') }}
),

groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

ticket_form as (
/*
    Takes the first instance of the form. In most cases, the fields in this form history table do not change so this doesn't
    make a difference
 */ --noqa
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_form_history') }}
    qualify row_number() over (partition by form_id order by created_at asc) = 1
),

final as (
    select
        ticket_field_history.ticket_id,
        nullif(ticket_field_history.user_id, -1) as user_id,
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'field_name', 'ticket_field_history.updated']) }} as tickets_field_history_unique_id,

        ticket_field_history.field_name::string as field_name_raw,
        coalesce(custom_fields.title, ticket_field_history.field_name)::string as field_name,
        ticket_field_history.value as field_value_raw,
        coalesce(
            groups.name,
            -- we've got used to using the "raw field" value for status (ie. lower case, shorter)
            iff(ticket_field_history.field_name = 'status', ticket_field_history.value, field_options.name),
            requester_or_assignee.name,
            ticket_form.name,
            ticket_field_history.value
        )::string as field_value,
        updated_by_user.name as updated_by_user_name,
        updated_by_user.role as updated_by_user_role,

        ticket_field_history.updated as field_updated_at,

        ticket_field_history.is_update_active

    from ticket_field_history
        left join custom_fields
            on ticket_field_history.field_name::string = custom_fields.custom_field_id::string
        left join field_options
            on ticket_field_history.value::string = field_options.value::string
        left join groups
            on ticket_field_history.value::string = groups.group_id::string
        left join zd_users as requester_or_assignee
            on
                ticket_field_history.value::string = requester_or_assignee.user_id::string
                and ticket_field_history.field_name in ('assignee_id', 'requester_id')
        left join zd_users as updated_by_user
            on ticket_field_history.user_id = updated_by_user.user_id
        left join ticket_form
            on ticket_field_history.value::string = ticket_form.form_id::string
)

select
    *,
    -- Identify incremental records
    {% if is_incremental() -%} --noqa: disable=PRS
        'incremental'::text
    {%- else -%}
        'full'::text
    {%- endif %} as build_source
from final
