{%- macro filter_out_test_entity_id(column_name) -%}
not exists (select 1 from {{ ref('stg_test_legal_entities') }} tt where tt.test_legal_entity_id = {{ column_name }} )
{% endmacro %}