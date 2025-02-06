{% set warehouse_ = params.warehouse_ | default("placeholder") %}
{% set messages_table = params.messages_table | default("placeholder") %}
{% set messages_view = params.messages_view | default("placeholder") %}
{% set events_table = params.events_table | default("placeholder") %}
{% set events_view = params.events_view | default("placeholder") %}
{% set messages_columns = params.messages_columns | default("placeholder") %}
{% set events_columns = params.events_columns | default("placeholder") %}


use warehouse {{ warehouse_ }};


create or replace table {{ messages_table }}
(
    {% for column in messages_columns %}

        "{{ column.upper() }}" varchar,
    {% endfor %}

    run_timestamp timestamp_ltz default current_timestamp ()
);

create or replace view {{ messages_view }} as
select
    {% for column in messages_columns %}
        {% if column.upper() == "TO" %}
            "{{ column.upper() }}" as "{{ column.lower().replace(" ", "_") }}",
        {% else %}
            "{{ column.upper() }}" as {{ column.lower().replace(" ", "_") }},
        {% endif %}
    {% endfor %}
    run_timestamp
from {{ messages_table }};

create or replace table {{ events_table }}
(
    {% for column in events_columns %}
        "{{ column.upper() }}" varchar,
    {% endfor %}
    run_timestamp timestamp_ltz default current_timestamp ()
);

create or replace view {{ events_view }} as
select
    {% for column in events_columns %}
        {% if column.upper() == "TO" %}
            "{{ column.upper() }}" as "{{ column.lower().replace(" ", "_") }}",
        {% else %}
            "{{ column.upper() }}" as {{ column.lower().replace(" ", "_") }},
        {% endif %}
    {% endfor %}
    run_timestamp
from {{ events_table }};
