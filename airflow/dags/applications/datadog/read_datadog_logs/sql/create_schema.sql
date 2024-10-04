{% from 'vars.jinja' import warehouse_, datadog_table, url_, stage_ with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set evaluation_scores_table = evaluation_scores_table | default("placeholder") %}
{% set evaluations_table = evaluations_table | default("placeholder") %}
{% set stage_ = stage_ | default("placeholder") %}
{% set url_ = url_ | default("placeholder") %}

use role loader;
use warehouse {{ warehouse_ }};
use schema raw.api;

create or replace file format datadog_json_format
    type = 'JSON'
;

create stage if not exists {{ stage_ }}
    URL = '{{ url_ }}'
    STORAGE_INTEGRATION = S3_DEEL_DATA_INTEG
    file_format = (format_name = datadog_json_format)
;

create table if not exists {{ datadog_table }}
(
    agent varchar,
    request variant,
    response variant,
    reqId varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp(),
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);
