-- invoice_event_log.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

{% set invoice_fields = ('amount', 'status', 'contractor_profile_id', 'currency', 'recipient_legal_entity_id', 'sender_legal_entity_id',
    'due_date', 'issued_at') %}

{% set line_item_fields = ('amount', 'description') %}

with invoices as ( -- this cte filters invoices to set of records that should be considered for immutability violation
    select
        invoice_id,
        contract_id::varchar as contract_id,
        contractor_profile_id::varchar as contractor_profile_id,
        status::varchar as status,
        amount::varchar as amount,
        currency::varchar as currency,
        recipient_legal_entity_id::varchar as recipient_legal_entity_id,
        sender_legal_entity_id::varchar as sender_legal_entity_id,
        due_date::varchar as due_date,
        issued_at::varchar as issued_at,
        dbt_valid_from as snapshot_at
    from {{ ref('deel_public__invoice_snapshot') }}
    where
        status in ('pending', 'processing', 'paid')
        and deleted_at is null
),

line_items as (
    select distinct
        hr.hourly_report_id,
        hr.invoice_id,
        hr.status::varchar as status,
        hr.amount::varchar as amount,
        hr.description::varchar as description,
        hr.dbt_valid_from::timestamp_ntz as snapshot_at
    from
        {{ ref('hourly_report_snapshot') }} as hr
        inner join invoices as i
            on i.invoice_id = hr.invoice_id
),

generate_invoice_events as ( -- this cte generates invoice events from the filtered invoice cte
    {% for field in invoice_fields %}
        select
            invoice_id,
            null as hourly_report_id,
            'invoice' as event_type,
            '{{ field }}' as modification_type,
            {{ field }} as new_value,
            lag(new_value) over (partition by invoice_id order by snapshot_at) as old_value,
            coalesce(new_value != old_value,true,false) as is_value_diff,
            coalesce(rank() over (partition by invoice_id order by snapshot_at) = 1,false) as is_first_record,
            snapshot_at
        from invoices
        {% if not loop.last %}
        union
        {%- endif %}
    {% endfor %}
),

generate_line_item_events as ( -- this cte generates line_item events from the filtered line_item cte
    {% for field in line_item_fields %}
        select
            invoice_id,
            hourly_report_id,
            'line_item' as event_type,
            '{{ field }}' as modification_type,
            {{ field }} as new_value,
            lag(new_value) over (partition by hourly_report_id order by snapshot_at) as old_value,
            coalesce(new_value != old_value,true,false) as is_value_diff,
            coalesce(rank() over (partition by hourly_report_id order by snapshot_at) = 1,false) as is_first_record,
            snapshot_at
        from line_items
        {% if not loop.last %}
        union
        {%- endif %}
    {% endfor %}
),

union_invoices_and_line_items as (
    select *
    from generate_invoice_events

    union

    select *
    from generate_line_item_events
),

final as (
    select
        {{ dbt_utils.surrogate_key(['events.invoice_id', 'events.hourly_report_id', 'events.event_type' ,'events.modification_type', 'events.snapshot_at']) }} as unique_key,
        events.invoice_id,
        events.hourly_report_id,
        i.contract_id,
        i.contractor_profile_id,
        i.status as invoice_status,
        li.status as line_item_status,
        events.event_type,
        events.modification_type,
        events.old_value,
        events.new_value,
        events.snapshot_at
    from
        union_invoices_and_line_items as events
        left join invoices as i
            on i.invoice_id = events.invoice_id
            and i.snapshot_at = events.snapshot_at
        left join line_items as li
            on li.hourly_report_id = events.hourly_report_id
            and li.snapshot_at = events.snapshot_at
    where
        events.is_value_diff = true
        and events.is_first_record = false
        and not (events.old_value is null and events.new_value is null)

)

select *
from final
