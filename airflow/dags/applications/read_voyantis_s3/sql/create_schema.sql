{% from 'vars.jinja' import warehouse_, voyantis_predictions, url_, stage_, role_ with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set voyantis_predictions = voyantis_predictions | default("placeholder") %}
{% set stage_ = stage_ | default("placeholder") %}
{% set url_ = url_ | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
use schema raw.api;

create or replace file format voyantis_csv_format
    type = 'CSV'
    field_optionally_enclosed_by = '"'
    escape_unenclosed_field = NONE
    escape = '\\'
    record_delimiter = '\n'
    field_delimiter = ','
    skip_header = 1
    trim_space = true
;

create stage if not exists {{ stage_ }}
    URL = '{{ url_ }}'
    STORAGE_INTEGRATION = S3_DEEL_DATA_INTEG
    file_format = (format_name = voyantis_csv_format)
;

create table if not exists {{ voyantis_predictions }}
(
    prediction_creation_time varchar,
    user_id varchar,
    prediction_type varchar,
    prediction_value varchar,
    prediction_period varchar,
    user_acquisition_time varchar,
    prediction_date varchar,
    trigger_time varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp(),
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);

