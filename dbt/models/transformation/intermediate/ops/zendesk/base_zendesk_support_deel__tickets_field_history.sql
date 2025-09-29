--base_zendesk_support_deel__tickets_field_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'ops',
    tags = ['zendesk_support'],
    unique_key = 'tickets_field_history_unique_id',
    on_schema_change = 'sync_all_columns',
    incremental_strategy = 'delete+insert'
) }}

/* Jinja cannot handle comments in sets so I am documenting the field mapping here:
    'assignee_id',
    'status',
    'group_id',
    'requester_id', -- used in zendesk_support_deel__tickets_history_fact
    '4461424146449', -- Agent CSAT Score, used in zendesk_support_deel__satisfaction_rating
    '4595401191825', -- Agent CSAT Followup, used in zendesk_support_deel__satisfaction_rating
    '20960590178705', -- CSAT Issue Type, used in zendesk_support_deel__satisfaction_rating
    '19851383614225', -- Negative CSAT, used in zendesk_support_deel__satisfaction_rating
    '4454726412561', -- EOR Quotes - Root Cause, used in zendesk_support_deel__tickets
    '360027305438', -- Product Area, used in zendesk_support_deel__tickets
    '6074219325713', -- What is your request or inquiry related to?, used in zendesk_support_deel__tickets
    '17121224366737', -- How easy/difficult was this to handle?, used in zendesk_support_deel__tickets
    '17121250658833', -- Was screen sharing used?, used in zendesk_support_deel__tickets
    '17541277878673', -- Incident Type, used in zendesk_support_deel__tickets
    '1900004961013', -- deel advance decision, used in zendesk_support_deel__tickets
    '15434374746641', -- Briefly explain what happened, used in zendesk_support_deel__tickets
    '15238652109841', -- Why was SLA breached?, used in zendesk_support_deel__tickets
    '1900004963053', -- poa decision, used in zendesk_support_deel__tickets
    '17150989414929', -- Link to OpenDeel article used, used in zendesk_support_deel__tickets
    '6740618547985', -- Ex escalated ticket, used in zendesk_support_deel__tickets
    '8448928283921' -- Payroll Escalated ticket, used in zendesk_support_deel__tickets
    '24521908733969' -- Assignee when FRT breached, used in SLA breaches
    '27086991233553' -- Falcon reported
    '27494697816849' -- Deel AI Conversation ID
 */
-- below is the set of fields that we use downstream, if more fields are needed we should add
-- to this list and update the 'documentation' above
{% set used_fields = (
  'assignee_id',
  'status',
  'group_id',
  'requester_id',
  '4461424146449',
  '4595401191825',
  '20960590178705',
  '19851383614225',
  '4454726412561',
  '360027305438',
  '6074219325713',
  '17121224366737',
  '17121250658833',
  '17541277878673',
  '1900004961013',
  '15434374746641',
  '15238652109841',
  '1900004963053',
  '17150989414929',
  '6740618547985',
  '8448928283921',
  '24521908733969',
  '27086991233553',
  '33236347017361',
  '36827039686161',
  '36827001842449',
  '36827000208145',
  '28305186218641',
  '28305161767953',
  '27494697816849'
) %}


with ticket_field_history as (
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_field_history') }}
    -- to improve efficiency, filter only for fields that are referenced downstream
    where
        field_name in {{ used_fields }}

    {% if is_incremental() %} --noqa
        -- this filter will only be applied on an incremental run
        -- (uses >= to include records arriving later on the same day as the last run of this model)
            and updated >= (select dateadd(day, -7, max(field_updated_at)) from {{ this }}) -- noqa

    {% endif %} -- noqa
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

ticket_form as ( --Takes the first instance of the form. In most cases, the fields in this form history table do not change so this doesn't make a difference
    select *
    from {{ ref('stg_zendesk_support_deel__tickets_form_history') }}
    qualify row_number() over (partition by form_id order by created_at asc) = 1
),

final as (
    select

        -- IDs
        ticket_field_history.ticket_id,
        ticket_field_history.user_id as user_id,
        ticket_field_history.unique_key as tickets_field_history_unique_id,

        -- Strings
        ticket_field_history.field_name::string as field_name_raw,
        coalesce(custom_fields.title, ticket_field_history.field_name)::string as field_name,
        ticket_field_history.value as field_value_raw,
        coalesce(
            groups.name,
            -- we've got used to using the "raw field" value for status (ie. lower case, shorter)
            iff(ticket_field_history.field_name = 'status', ticket_field_history.value, field_options.name),
            requester_assignee.name,
            ticket_form.name,
            ticket_field_history.value
        )::string as field_value,
        updated_by_user.name as updated_by_user_name,
        updated_by_user.role as updated_by_user_role,

        -- Booleans
        updated_by_user.is_automation_user as is_updated_by_automation_user,

        -- Timestamps
        ticket_field_history.updated as field_updated_at

    from ticket_field_history
        left join custom_fields
            on ticket_field_history.field_name::string = custom_fields.custom_field_id::string
        left join field_options
            on ticket_field_history.value::string = field_options.value::string
        left join groups
            on ticket_field_history.value::string = groups.group_id::string
        left join zd_users as requester_assignee
            on
                ticket_field_history.value::string = requester_assignee.user_id::string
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
