--- base__int_zendesk_support_deel__tags_events.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

--Purpose of this Macro model is to automate a manual process involving the insertion of events into DBT code and their propagation throughout the data pipeline until they're visualized in Looker.
--By utilizing a Google Sheet as a centralized source of truth, stakeholders and developers can track tasks linked to specific events. The Macro ingests this Google Sheet into our warehouse staging file, allowing us to iterate over each row in the manual mapping and assign event names and categories.
--This facilitates the creation of case statements for event categories, streamlining the process and ensuring accuracy in both 1-to-1 mappings and mappings linking events to categories.

{% set my_seed_filtered_tags %}
 select
    listagg(iff( event_name = 'compiled', sql_key, null)) as tags_list_ins,
    listagg(iff( event_name != 'compiled', sql_key, null)) as tags_list_likes
from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
{% endset %}

{% set results_filtered_tags = run_query(my_seed_filtered_tags) %}
{% if execute %}
    {% set results_filtered_tags = results_filtered_tags.rows.values() %}
{% else %}
        {% set results_filtered_tags = [] %}
    {% endif %}

--2: my_seed_sql_query is used to iterate over each row of manual events indicated in the Gsheet
{% set my_seed_sql_query %}
 select event_name, event_category, sql_logic from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
 where event_name != 'compiled'
{% endset %}

{% set results = run_query(my_seed_sql_query) %}
{% if execute %}
    {% set results_descriptions = results.rows.values() %}
{% else %}
        {% set results_descriptions = [] %}
    {% endif %}

--3: CTE to filter only the tags we care to improve performance, that are mapped to manual events in the Gsheet
with filtered_tags as (
    select
        ticket_id,
        tag,
        updated
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
    where
        is_tagged = true
        and user_id not in (387334646758, 9673283190289)
        and (
            tag in
            {% for row in results_filtered_tags %}{{ row[0] }}--noqa
            {{ row[1] }})--noqa
    {% endfor %}
),----filtering tags in a list (list_ins) & filtering tags containing a specified pattern in the tag (list_likes)

zd_tickets as (
    select
        ticket_id
    from
        {{ ref('stg_zendesk_support_deel__tickets') }}
),

zd_tickets as (
    select
        group_id,
        name,
        group_category
    from
        {{ ref('stg_zendesk_support_deel__groups') }}
),

zd_tickets as (
    select
        user_id,
        email
    from
        {{ ref('stg_zendesk_support_deel__users') }}
),
--4:creating intermediate CTE joining other conditions mapped to events
int_table as (
    select
        t.ticket_id,
        g.name as group_name,
        g.group_category,
        tg.tag,
        tg.updated,
        u.email
    from
        {{ ref('stg_zendesk_support_deel__tickets') }} as t
        left join
            {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join
            filtered_tags as tg
            on t.ticket_id = tg.ticket_id
        left join
            {{ ref('stg_zendesk_support_deel__users') }} as u
            on t.requester_id = u.user_id
),

--5:CTE to determine if a ticket has a tag inserted from the list defined in the Gsheet
tags_boolean as (
    select
        ticket_id,{% for row in results_descriptions %}
            boolor_agg({{ row[2] }}) as {{ row[0] }},--noqa -- true if ticket has the tag
            min(case when {{ row[2] }} then updated end) as {{ row[0] }}_at{% if not loop.last %},--noqa -- timestamp of the tag
            {% endif %}{% endfor %}
    from
        int_table
    group by 1
),

--6:CTE to mapp events to categories to automate case statements
tags_categories as (
    select
        ticket_id,
        {% for unique_row_value in results_descriptions|map(attribute=1)|reject('none')|unique %} --for each category, determines the event
            max(case
                {% for row in results_descriptions %}
                    {%- if row[1] == unique_row_value -%}
                        when {{ row[2] }} then initcap(replace(split_part('{{ row[0] }}', '__', 2), '_', ' '))--noqa
                        {%- endif %}
                    {% if not loop.last %}
                        {% if row[1] == unique_row_value %}
                        {% endif %}
                    {% endif %}
                {% endfor %}
            end) as {{ unique_row_value }}--noqa
            {% if not loop.last %}, {% endif %}--noqa
        {% endfor %}--noqa
    from
        int_table
    group by 1
)

select
    tb.*,
    tc.* exclude (ticket_id)
from
    tags_boolean as tb
    left join tags_categories as tc
        on tb.ticket_id = tc.ticket_id
