{% from 'vars.jinja' import warehouse_, grants_table, run_id with context %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set grants_table = grants_table | default("placeholder") %}

{% set grant_type = ti.task_id.split(".")[0] | default("placeholder") %}
{% set name_list = ti.xcom_pull(task_ids=grant_type ~ ".ingest_" ~ grant_type) | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}


use role monitoring;
use warehouse {{ warehouse_ }};

{% for item in name_list %}
    show grants on role "{{ item['name'] }}";
    insert into {{ grants_table }}
    (
        created_on,
        privilege,
        granted_on,
        name,
        granted_to,
        grantee_name,
        grant_option,
        granted_by,
        granted_by_role_type,
        type,
        run_id,
        run_timestamp
    )
    select
        "created_on",
        "privilege",
        "granted_on",
        "name",
        "granted_to",
        "grantee_name",
        "grant_option",
        "granted_by",
        "granted_by_role_type",
        'on_role',
        '{{ run_id }}' as run_id,
        current_timestamp
    from table(result_scan(last_query_id()));
{% endfor %}


{% for item in name_list %}
    show grants to role "{{ item['name'] }}";
    insert into {{ grants_table }}
    (
        created_on,
        privilege,
        granted_on,
        name,
        granted_to,
        grantee_name,
        grant_option,
        granted_by,
        type,
        run_id,
        run_timestamp
    )
    select
        "created_on",
        "privilege",
        "granted_on",
        "name",
        "granted_to",
        "grantee_name",
        "grant_option",
        "granted_by",
        'to_role',
        '{{ run_id }}' as run_id,
        current_timestamp
    from table(result_scan(last_query_id()));
{% endfor %}




