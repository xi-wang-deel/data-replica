{% macro ddd_secure_view_by_organization( model_name = "") %}

with {{ ddd_security_cte_by_account(primary_id = "organization_id", sec_alias = "sec_cte") }}

select src.*
from {{ ref(model_name) }} as src
{{ ddd_inner_join_on_security_cte(join_key = "organization_id", left_alias = "src", sec_alias="sec_cte") }}

{% endmacro %}
