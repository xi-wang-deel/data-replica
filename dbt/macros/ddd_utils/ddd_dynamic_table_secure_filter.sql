{% macro dynamic_table_secure_filter(table_name, exclude_columns=[]) %}

with final as (
    select {% if exclude_columns %}* exclude({{ exclude_columns | join(", ") }}){% else %}*{% endif %}
    from {{ ref(table_name) }} as table_ref
    where table_ref.organization_id in (
        select organization_id
        from {{ ref('organization_access_entitlements') }}
        where snowflake_account is not null
    )
)

select * from final

{% endmacro %}
