{% macro ddd_security_cte_by_account( primary_id = "organization_id", sec_alias="sec_cte") %}

{{ sec_alias }} as (
    select distinct
         {{ primary_id }}
    from {{ source('customer_analytics', 'organization_access_entitlements') }}
    {% if model.config.secure == True %}
        where upper(snowflake_account) = current_account()
    {% else %}
        where snowflake_account = 'View Config Not Secure'
    {% endif %}
)

{% endmacro %}