{% from 'vars.jinja' import warehouse_, role_, api_schema, salesforce_failures_table, file_format, stage_, url_, s3_int with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set salesforce_failures_table = salesforce_failures_table | default("placeholder") %}
{% set file_format = file_format | default("placeholder") %}
{% set stage_ = stage_ | default("placeholder") %}
{% set url_ = url_ | default("placeholder") %}
{% set s3_int = s3_int | default("placeholder") %}
{% set api_schema = api_schema | default("placeholder") %}


use role {{ role_ }};
use warehouse {{ warehouse_ }};

use schema {{ api_schema }};


create table if not exists {{ salesforce_failures_table }}
(
    sf__Id varchar,
    sf__Error varchar,
    data variant,
    sf__Object varchar,
    to_ignore boolean,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp()
);


create or replace file format {{ file_format }}
    type = 'JSON'
;

create stage if not exists {{ stage_ }}
    URL = '{{ url_ }}'
    STORAGE_INTEGRATION = {{ s3_int }}
    file_format = (format_name = {{ file_format }})
;
