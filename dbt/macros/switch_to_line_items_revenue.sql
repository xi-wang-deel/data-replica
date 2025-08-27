{% macro switch_to_line_items_revenue() %}

  {% set ready_to_switch_list = [] %}

  {% if execute %}
    {% set ready_to_switch_sql %}
      select distinct revenue_stream_id from {{ ref('line_item_revenue_mapping') }}
    {% endset %}

    {% set results = run_query(ready_to_switch_sql) %}

    {% set ready_to_switch_list = results.columns[0].values() %}
  {% endif %}

  ((
    revenue_stream_id in (
      {%- for stream_id in ready_to_switch_list -%}
        '{{ stream_id }}'
        {%- if not loop.last -%}
          ,
        {%- endif -%}
      {%- endfor -%}
    ) and revenue_date < '2025-01-01'
  )
  or
  (
    revenue_stream_id not in (
      {%- for stream_id in ready_to_switch_list -%}
        '{{ stream_id }}'
        {%- if not loop.last -%}
          ,
        {%- endif -%}
      {%- endfor -%}
    )
  ))

{% endmacro %}