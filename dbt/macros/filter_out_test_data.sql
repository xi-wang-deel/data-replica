{%- macro filter_out_test_data(contract_id_field, profile_id_field, team_id_field, organization_id_field) -%}
TRUE -- dummy value for master macro
{%- if contract_id_field is defined %}
    AND {{ filter_out_test_contract_id(contract_id_field) }}
{%- endif %}
{%- if profile_id_field is defined %}
    AND {{ filter_out_test_profile_id(profile_id_field) }}
{%- endif %}
{%- if team_id_field is defined %}
    AND {{ filter_out_test_team_id(team_id_field) }}
{%- endif %}
{%- if organization_id_field is defined %}
    AND {{ filter_out_test_org_id(organization_id_field) }}
{%- endif %}
{% endmacro %}
