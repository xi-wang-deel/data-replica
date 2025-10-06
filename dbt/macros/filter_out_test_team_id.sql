{%- macro filter_out_test_team_id(column_name) -%}
not exists (select 1 from {{ ref('stg_test_teams') }} tt where tt.test_team_id = {{ column_name }} )
{% endmacro %}