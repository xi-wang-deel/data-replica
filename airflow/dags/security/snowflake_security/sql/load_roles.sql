{% from 'vars.jinja' import warehouse_, roles_table, roles_active_view, run_id with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set roles_table = roles_table | default("placeholder") %}
{% set roles_active_view = roles_active_view | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}


use role monitoring;
use warehouse {{ warehouse_ }};

show roles;

insert into {{ roles_table }}
(
    created_on,
    name,
    is_default,
    is_current,
    is_inherited,
    assigned_to_users,
    granted_to_roles,
    granted_roles,
    owner,
    comment,
    run_id,
    run_timestamp
)
select
    "created_on",
    "name",
    "is_default",
    "is_current",
    "is_inherited",
    "assigned_to_users",
    "granted_to_roles",
    "granted_roles",
    "owner",
    "comment",
    '{{ run_id }}' as run_id,
    current_timestamp
from table(result_scan(last_query_id()));


select name as "name"
from {{ roles_active_view }};
