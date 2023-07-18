{% macro generate_admin_link(entity, identifier) -%}
    {%- set base_url = 'https://admin.deel.network/' -%}

    {% if entity == 'user' -%}
        '{{ base_url }}' || 'users/' || {{ identifier }} || '/profile'
    {%- elif entity == 'organization' %}
        '{{ base_url }}' || 'organizations/' || {{ identifier }} || '/overview'
    {%- elif entity == 'invoice' %}
        '{{ base_url }}' || 'invoices/single/' || {{ identifier }}
    {%- elif entity == 'contract' %}
        '{{ base_url }}' || 'contracts/' || {{ identifier }}
    {%- elif entity == 'contracts_new' %}
        '{{ base_url }}' || 'contracts_new/' || {{ identifier }}
    {%- else -%}
        null
    {%- endif %}
{%- endmacro %}
