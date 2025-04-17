{% macro dynamic_table_config(schema_name, tags_list, target_lag_value) %}
    {%- set db_name = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB') -%}
    {%- set is_production = db_name == 'CUSTOMER_ANALYTICS_REPORTING' -%}

    {{ log("Database name: " ~ db_name, info=true) }}
    {{ log("Is production: " ~ is_production, info=true) }}

    {%- set config_dict = {
        "materialized": "dynamic_table" if is_production else "table",
        "schema": schema_name,
        "tags": tags_list,
        "database": env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    } -%}

    {%- if is_production -%}
        {%- do config_dict.update({
            "refresh_strategy": "incremental",
            "on_configuration_change": "apply",
            "target_lag": target_lag_value,
            "snowflake_warehouse": "TRANSFORMING",
        }) -%}
    {%- endif -%}

    {{ return(config_dict) }}
{% endmacro %}