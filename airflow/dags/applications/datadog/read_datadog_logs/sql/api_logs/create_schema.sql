{% from 'vars.jinja' import warehouse_, datadog_table, url_, stage_, role_, database_, schema_, storage_integration_ with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set table_ = datadog_table | default("placeholder") %}
{% set database_ = database_ | default("placeholder") %}
{% set schema_ = schema_ | default("placeholder") %}

{% set stage_ = stage_ | default("placeholder") %}
{% set url_ = url_ | default("placeholder") %}
{% set storage_integration_ = storage_integration_ | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};

use schema {{ database_ }}.{{ schema_ }};

create or replace file format datadog_json_format
type = 'JSON';

create stage if not exists {{ stage_ }} --noqa
    url = '{{ url_ }}'
    storage_integration = {{ storage_integration_ }}
    file_format = (format_name = datadog_json_format);

create table if not exists {{ table_ }} --noqa
(
    agent varchar,
    request variant,
    response variant,
    reqId varchar, --noqa
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp,
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);
