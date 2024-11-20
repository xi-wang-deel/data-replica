{% macro ddd_inner_join_on_security_cte(join_key = "organization_id", left_alias = "src", sec_alias="sec_cte") %}

inner join sec_cte as sec
on {{ left_alias }}.{{join_key}} = sec.{{join_key}}

{% endmacro %}
