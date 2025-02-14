{%- macro filter_out_test_contract_oid(column_name) -%}
not exists (select 1 from {{ ref('stg_test_contracts') }} tt where tt.test_contract_oid = {{ column_name }} )
{% endmacro %}