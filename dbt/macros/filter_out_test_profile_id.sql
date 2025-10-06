{%- macro filter_out_test_profile_id(column_name) -%}
not exists (select 1 from {{ ref('stg_test_profiles') }} tt where tt.test_profile_id = {{ column_name }} )
{% endmacro %}