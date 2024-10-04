{% from 'vars.jinja' import run_id, stage_, datadog_table, warehouse_, days, force_load with context %}

{% set stage_ = stage_ | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}
{% set table_ = datadog_table | default("placeholder") %}
{% set force_load = force_load | default("placeholder") %}
{% set days = days | default("placeholder") %}
{% set warehouse_ = warehouse_ | default("placeholder") %}

use role loader;
use warehouse {{ warehouse_ }};
use schema raw.api;
begin transaction;
{% for day in days %}
    {% if force_load %}
        delete from {{ table_ }} where metadata_filename like '%{{ day }}%';
    {% endif %}
    copy into {{ table_ }} (
        agent,
        request,
        response,
        reqId,
        run_id,
        run_timestamp,
        metadata_file_last_modified,
        metadata_filename,
        metadata_file_row_number
    )
    from
    (
        select
            $1:agent::varchar as agent,
            $1:request::varchar as request,
            $1:response::varchar as response,
            $1:reqId::varchar as reqId,
            '{{ run_id }}' as run_id,
            current_timestamp as run_timestamp,
            metadata$file_last_modified as metadata_file_last_modified,
            metadata$filename as metadata_filename,
            metadata$file_row_number as metadata_file_row_number
        from
            @{{ stage_ }} (pattern => '.*prod.*{{ day }}.*.log')
    )
    {% if force_load %}
        force = true
    {% endif %}
    ;
{% endfor %}
commit;
