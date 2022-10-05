{%- macro filter_out_test_org_id(column_name) -%}
not exists (select 1 from {{ ref('stg_test_organizations') }} tt where tt.test_org_id = {{ column_name }} )
{% endmacro %}