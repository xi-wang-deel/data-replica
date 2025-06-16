-- stg_deel_public__invoice_line_item

{{
  config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'line_item_id',
    incremental_strategy = 'merge',
    schema = 'deel_public',
    on_schema_change = 'append_new_columns',
    tags = ['hourly', 'invoice_full_refresh'],
    post_hook = ['delete from {{this}} where _fivetran_deleted = true'],
  )
}}

{%- if is_incremental() -%}
    {%- set date_query -%}
    select max(_fivetran_synced) from {{ this }} -- noqa
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set max_date = date_result.columns[0].values()[0] -%}

        {{ log("Max Date: " ~ max_date, True) }} -- noqa
    {% endif %}
{% endif %}


with final as (
    select
        -- IDs
        id as line_item_id,
        invoice_id,
        report_id,
        public_id,
        refunded_line_item_id,
        -- strings
        type,
        sub_description,
        description,
        unit_type,
        tax_type,
        original_currency,
        metadata:"billableUnit":"billableUnitKey"::string as billable_unit_key,
        metadata:"billableUnit":"billableUnitValue"::string as billable_unit_value,
        -- numerics
        tax_rate,
        total,
        quantity,
        price_per_unit,
        original_currency_total,
        amount_refunded,
        parse_json(metadata['marginPercentage']::varchar) / 100 as markup_percentage,
        -- booleans
        _fivetran_deleted,
        -- dates
        metadata:"dateServiceStart"::date as date_service_start,
        metadata:"dateServiceEnd"::date as date_service_end,
        -- timestamps
        created_at,
        updated_at,
        _fivetran_synced,
        deleted_at,

        -- Semi-structured data
        metadata
    from {{ source('deel_public', 'invoice_line_item') }}
    where
        true
    {% if is_incremental() %} -- noqa
        and _fivetran_synced >= '{{ max_date }}' -- noqa
    {% endif %}
)

select *
from final
