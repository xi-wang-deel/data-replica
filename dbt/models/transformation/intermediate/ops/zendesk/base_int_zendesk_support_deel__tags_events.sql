--- base_int_zendesk_support_deel__tags_events.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

--Purpose of this Macro model is to automate a manual process involving the insertion of events into DBT code and their propagation throughout the data pipeline until they're visualized in Looker.
--By utilizing a Google Sheet as a centralized source of truth, stakeholders and developers can track tasks linked to specific events. The Macro ingests this Google Sheet into our warehouse staging file, allowing us to iterate over each row in the manual mapping and assign event names and categories.
--This facilitates the creation of case statements for event categories, streamlining the process and ensuring accuracy in both 1-to-1 mappings and mappings linking events to categories.

{% set filtered_tags %}
 select
    listagg(iff( event_name = 'compiled', sql_key, null)) as tags_list_ins,
    listagg(iff( event_name != 'compiled', sql_key, null)) as tags_list_likes
from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
where is_surfaced_to_snowflake
{% endset %}

{% set results_filtered_tags = run_query(filtered_tags) %}
{% if execute %}
    {% set results_filtered_tags = results_filtered_tags.rows.values() %}
{% else %}
        {% set results_filtered_tags = [] %}
    {% endif %}

--2: my_seed_sql_query is used to iterate over each row of manual events indicated in the Gsheet
{% set get_all_tags_logic %}
 select
     event_name,
     event_category,
     sql_logic
 from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
 where
     event_name != 'compiled'
     and is_surfaced_to_snowflake
{% endset %}

{% set all_tag_logic = run_query(get_all_tags_logic) %}
{% if execute %}
    {% set tags_list = all_tag_logic.rows.values() %}
{% else %}
    {% set tags_list = [] %}
{% endif %}

{% set get_min_timestamp_tags %}
 select
     event_name,
     event_category,
     sql_logic
 from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
 where
     event_name != 'compiled'
     and is_min_timestamp_calculated
{% endset %}

{% set min_tag_logic = run_query(get_min_timestamp_tags) %}
{% if execute %}
    {% set min_tags_list = min_tag_logic.rows.values() %}
{% else %}
    {% set min_tags_list = [] %}
{% endif %}

{% set get_max_timestamp_tags %}
 select
     event_name,
     event_category,
     sql_logic
 from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
 where
     event_name != 'compiled'
     and is_max_timestamp_calculated
{% endset %}

{% set max_tag_logic = run_query(get_max_timestamp_tags) %}
{% if execute %}
    {% set max_tags_list = max_tag_logic.rows.values() %}
{% else %}
    {% set max_tags_list = [] %}
{% endif %}

{% set get_user_id_tags %}
 select
     event_name,
     event_category,
     sql_logic
 from {{ ref('stg_google_sheets_deel__zendesk_manual_mappings_events') }}
 where
     event_name != 'compiled'
     and is_user_id_calculated
{% endset %}

{% set user_id_tag_logic = run_query(get_user_id_tags) %}
{% if execute %}
    {% set user_id_tags_list = user_id_tag_logic.rows.values() %}
{% else %}
    {% set user_id_tags_list = [] %}
{% endif %}

--3: CTE to filter only the tags we care to improve performance, that are mapped to manual events in the Gsheet
with filtered_tags as (
    select
        ticket_id,
        user_id,
        tag,
        updated
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
    where
        is_tagged = true
        -- Loop to create a list of all tags IN column tags_list_ins & LIKE tags_list_likes, to get only these from tag history
        and (--noqa
            tag in--noqa
            {% for row in results_filtered_tags %}{{ row[0] }}--noqa
            {{ row[1] }})--noqa
    {% endfor %}
),----filtering tags in a list (list_ins) & filtering tags containing a specified pattern in the tag (list_likes)

int_table as (-- 4:creating intermediate CTE joining other conditions mapped to events
    select
        t.ticket_id,
        g.name as group_name,
        g.group_category,
        tg.tag,
        tg.user_id,
        tg.updated,
        u.email
    from
        {{ ref('stg_zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join filtered_tags as tg
            on t.ticket_id = tg.ticket_id
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on t.requester_id = u.user_id
),

tags_boolean as (--5:CTE to determine if a ticket has a tag inserted from the list defined in the Gsheet
    select
        ticket_id,
        {% for row in tags_list %} --noqa ---- Loop to bring sql_logic for each row and assign the event_name to the dimension
            boolor_agg({{ row[2] }}) as {{ row[0] }}{% if not loop.last %},{% endif %} --noqa
        {% endfor %} --noqa

    from
        int_table
    group by 1
),

min_max as (--6:CTE to determine the moment the tag was inserted in the ticket
    select
        ticket_id,
        {% for row in min_tags_list %}--noqa
            min(case when {{ row[2] }} then updated end) as {{ row[0] }}_min_at,--noqa ---- Loop to bring sql_logic for each row and assign the event_name to the dimension
        {% endfor %}
        {% for row in max_tags_list %}
            max(case when user_id not in (387334646758, 9673283190289) and {{ row[2] }} then updated end) as {{ row[0] }}_max_at,
        {% endfor %}--noqa
        {% for row in user_id_tags_list %}
            min_by(user_id, case when {{ row[2] }} then updated end) as {{ row[0] }}_user_id,
        {% endfor %}--noqa
        min(iff(tag like 'organization_id_%', right(tag, charindex('_', reverse(tag)) - 1), null)) as ticket_linked_organization_id, --noqa
        min(
            iff(
                tag like 'deel_conversation_id_%',
                right(tag, charindex('_', reverse(tag) || '_') - 1),
                null
            )
        ) as tagged_deel_conversation_id  -- noqa
    from
        int_table
    group by 1
),

--7:CTE to mapp events to categories to automate case statements
tags_categories as (
    select
        ticket_id,
        {% for unique_row_value in tags_list|map(attribute=1)|reject('none')|unique %}--noqa ---loop for events associated with an event_category, to assign 1 value per distinct category
            max(case{% for row in tags_list %}{%- if row[1] == unique_row_value -%}--noqa
                    when {{ row[2] }} then initcap(replace(split_part('{{ row[0] }}', '__', 2), '_', ' ')){%- endif %}{% if not loop.last %}{% if row[1] == unique_row_value %}{% endif %}{% endif %}{% endfor %}--noqa
            end) as {{ unique_row_value }}{% if not loop.last %}, {% endif %}{% endfor %}--noqa
    from
        int_table
    group by 1
)

select
    {% for row in tags_list %}--noqa --loop to remove the false value from the results, for dimensions in event_name
            iff(tb.{{ row[0] }} = true, true, null) as {{ row[0] }},{% endfor %}--noqa
    mim.*,
    tc.* exclude (ticket_id)
from
    tags_boolean as tb
    left join min_max as mim
        on tb.ticket_id = mim.ticket_id
    left join tags_categories as tc
        on tb.ticket_id = tc.ticket_id
