{% from 'vars.jinja' import warehouse_, run_id, voyantis_predictions, stage_, role_ with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set voyantis_predictions = voyantis_predictions | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}
{% set stage_ = stage_ | default("placeholder") %}
{% set files_pattern = ti.xcom_pull(task_ids="read_voyantis_s3") | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
use schema raw.api;

copy into {{ voyantis_predictions }} (
    prediction_creation_time,
    user_id,
    prediction_type,
    prediction_value,
    prediction_period,
    user_acquisition_time,
    prediction_date,
    trigger_time,
    run_id,
    run_timestamp,
    metadata_file_last_modified,
    metadata_filename,
    metadata_file_row_number
)
from
(
    select
        $1 as prediction_creation_time,
        $2 as user_id,
        $3 as prediction_type,
        $4 as prediction_value,
        $5 as prediction_period,
        $6 as user_acquisition_time,
        $7 as prediction_date,
        $8 as trigger_time,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp,
        metadata$file_last_modified as metadata_file_last_modified,
        metadata$filename as metadata_filename,
        metadata$file_row_number as metadata_file_row_number
    from
        @{{ stage_ }} (pattern => '{{ files_pattern }}')
)
;
