{% macro dynamic_table_secure_filter(table_name) %}

with final as (
    select *
    from {{ ref(table_name) }} as table_ref
    where table_ref.organization_id in (
        select organization_id
        from {{ source('customer_analytics', 'organization_access_entitlements') }}
        where snowflake_account is not null
    )
)

select * from final

{% endmacro %}
