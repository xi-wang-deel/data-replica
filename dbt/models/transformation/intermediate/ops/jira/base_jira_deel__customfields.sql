-- base_jira_deel__customfields.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}

{% set my_seed_customfield_single_value_mapping_query %}
 select customfield_id, field_type, is_available_in_snowflake, field_snowflake_name, snowflake_field_selection
 from {{ ref('stg_google_sheets_deel__jira_manual_mappings_customfields') }}
 where field_snowflake_name != 'sla_name'
    and field_type = 'singlevalue'
{% endset %}

{% set results_customfields_singlevalue = run_query(my_seed_customfield_single_value_mapping_query) %}
{% if execute %}
    {% set results_mapping_customfields_single_value = results_customfields_singlevalue.rows.values() %}
{% else %}
        {% set results_mapping_customfields_single_value = [] %}
    {% endif %}

{% set my_seed_customfield_oshd_subcategory %}
 select customfield_id
 from {{ ref('stg_google_sheets_deel__jira_manual_mappings_customfields') }}
 where field_snowflake_name != 'sla_name'
    and field_type = 'singlevalue'
    and field_snowflake_name like 'oshd_subcategory__%'
{% endset %}

{% set results_customfield_oshd_subcategory = run_query(my_seed_customfield_oshd_subcategory) %}
{% if execute %}
    {% set results_mapping_customfields_subcategory = results_customfield_oshd_subcategory.rows.values() %}
{% else %}
        {% set results_mapping_customfields_subcategory = [] %}
    {% endif %}

{% set my_seed_customfield_oshd_main_category %}
 select customfield_id
 from {{ ref('stg_google_sheets_deel__jira_manual_mappings_customfields') }}
 where field_snowflake_name != 'sla_name'
    and field_type = 'singlevalue'
    and field_snowflake_name like 'main_category__%'
{% endset %}

{% set results_customfield_oshd_main_category = run_query(my_seed_customfield_oshd_main_category) %}
{% if execute %}
    {% set results_mapping_customfields_main_category = results_customfield_oshd_main_category.rows.values() %}
{% else %}
        {% set results_mapping_customfields_main_category = [] %}
    {% endif %}

{% set my_seed_customfield_multi_value_mapping_query %}
 select customfield_id, field_type, is_available_in_snowflake, field_snowflake_name, snowflake_field_selection
 from {{ ref('stg_google_sheets_deel__jira_manual_mappings_customfields') }}
 where field_snowflake_name != 'sla_name'
    and field_type = 'multivalue'
{% endset %}

{% set results_customfields_multivalue = run_query(my_seed_customfield_multi_value_mapping_query) %}
{% if execute %}
    {% set results_mapping_customfields_multi_value = results_customfields_multivalue.rows.values() %}
{% else %}
        {% set results_mapping_customfields_multi_value = [] %}
    {% endif %}


with issue_field_history as ( -- noqa: PRS-
    select
        ifh.*,
        iff(
            ifh.field_id in (
                {% for row in results_mapping_customfields_subcategory %} '{{ row[0] }}'{% if not loop.last %},{% endif %}
                {% endfor %}
            ), (rank() over (partition by ifh.issue_id order by ifh.issue_id, ifh.field_updated_at)), null
        ) as oshd_subcategory_field_updated_order_asc,
        iff(
            ifh.field_id in (
                {% for row in results_mapping_customfields_main_category %} '{{ row[0] }}'{% if not loop.last %},{% endif %}
                {% endfor %}
            ), (rank() over (partition by ifh.issue_id order by ifh.issue_id, ifh.field_updated_at)), null
        ) as l2_and_l3_main_or_sub_category_field_updated_order_asc
    from {{ ref('stg_jira_deel__issue_field_history') }} as ifh
    where
        ifh.is_active = true
        and ifh.value is not null
        and ifh.field_id in (
            {% for row in results_mapping_customfields_single_value %} '{{ row[0] }}'{% if not loop.last %},{% endif %}
            {% endfor %}
        )
),

active_issue_multiselect_history as (
    select imh.*
    from {{ ref('stg_jira_deel__issue_multiselect_history') }} as imh
    where
        imh.is_active = true
        and imh.field_id in (
            {% for row in results_mapping_customfields_multi_value %} '{{ row[0] }}'{% if not loop.last %},{% endif %}
            {% endfor %}
        )
),

field_option as (
    select *
    from {{ ref('stg_jira_deel__field_option') }}
),

asset_object as (
    select *
    from {{ ref('stg_jira_deel__asset_object') }}
),

jira_user as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

active_issue_field_history_fields_mappings as (
    select
        active_fh.issue_id,
        {% for row in results_mapping_customfields_single_value %}
            min(iff(
                active_fh.field_id = '{{ row[0] }}'
                {% if row[4] == 'value' %}
                    , active_fh.{{ row[4] }},--noqa
                {% elif row[4] == 'jira_user_name' %}
                    , jira_user.user_name,--noqa
                {% elif row[4] == 'zendesk_user_name' %}
                    , zd_user.user_id,--noqa
                {% elif row[3].startswith('oshd_subcategory__') %}
                    and field_opt.field_option_name is not null and active_fh.oshd_subcategory_field_updated_order_asc = 1, field_opt.field_option_name,-- noqa: PRS
                {% elif row[3].startswith('main_category__') %}
                    and field_opt.field_option_name is not null and active_fh.l2_and_l3_main_or_sub_category_field_updated_order_asc = 1, field_opt.field_option_name,-- noqa: PRS
                {% else %}
                    , coalesce(field_opt.field_option_name, asset.asset_object_label),--noqa
                {% endif %}
                null
            )) as {{ row[3] }}{% if not loop.last %},{% endif %}
        {% endfor %}

    from
        issue_field_history as active_fh
        left join field_option as field_opt
            on field_opt.id::string = active_fh.value::string
        left join asset_object as asset
            on asset.asset_object_value::string = active_fh.value::string
        left join jira_user as jira_user
            on active_fh.value = jira_user.id
        left join jira_user as jira_author
            on active_fh.author_id = jira_author.id
        left join {{ ref('stg_zendesk_support_deel__users') }} as zd_user
            on zd_user.user_id::string = active_fh.value::string
    group by 1
    order by 1 asc

),

active_issue_multiselect_history_fields_mappings as (
    select
        active_imh.issue_id,
        {% for row in results_mapping_customfields_multi_value %}
            listagg(
                iff(
                    active_imh.field_id = '{{ row[0] }}',
                    {% if row[4] == 'value' %}
                        active_imh.{{ row[4] }},
                    {% elif row[4] == 'jira_user_name' %}
                        jira_user.user_name, --noqa
                    {% else %}
                        coalesce(field_opt.field_option_name, asset_object_label),
                    {% endif %}
                    null
                ),
                ', '
            ) within group (
                order by
                    {% if row[4] == 'value' %}
                        active_imh.{{ row[4] }}
                    {% elif row[4] == 'jira_user_name' %}
                    jira_user.user_name
                {% else %}
                    coalesce(field_opt.field_option_name, asset.asset_object_label)
                {% endif %}
            ) as {{ row[3] }}{% if not loop.last %},{% endif %}
        {% endfor %}

    from
        active_issue_multiselect_history as active_imh
        left join field_option as field_opt
            on field_opt.id::string = active_imh.value::string
        left join asset_object as asset
            on asset.asset_object_value::string = active_imh.value::string
        left join jira_user as jira_user
            on active_imh.value = jira_user.id
        left join jira_user as jira_author
            on active_imh.author_id = jira_author.id
    group by 1
    order by 1 asc

)

select
    fm.*,
    {% for row in results_mapping_customfields_multi_value
    %}iff(mm.{{ row[3] }} = '', null, mm.{{ row[3] }}) as {{ row[3] }}{% if not loop.last %},{% endif %}
{% endfor %}--noqa
from
    active_issue_field_history_fields_mappings as fm
    left join active_issue_multiselect_history_fields_mappings as mm
        on fm.issue_id = mm.issue_id
