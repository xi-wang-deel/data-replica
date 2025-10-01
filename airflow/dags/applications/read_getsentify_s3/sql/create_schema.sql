{% from 'vars.jinja' import warehouse_, evaluation_scores_table, evaluations_table, url_, stage_, dispute_score_table, disputes_table with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set evaluation_scores_table = evaluation_scores_table | default("placeholder") %}
{% set dispute_score_table = dispute_score_table | default("placeholder") %}
{% set evaluations_table = evaluations_table | default("placeholder") %}
{% set disputes_table = disputes_table | default("placeholder") %}
{% set stage_ = stage_ | default("placeholder") %}
{% set url_ = url_ | default("placeholder") %}

use role loader;
use warehouse {{ warehouse_ }};
use schema raw.api;

create or replace file format sentify_csv_format
type = 'CSV'
field_optionally_enclosed_by = '"'
escape_unenclosed_field = none
escape = '\\'
record_delimiter = '\n'
field_delimiter = ','
skip_header = 1
trim_space = true;

create stage if not exists {{ stage_ }}  --noqa
    URL = '{{ url_ }}'
    STORAGE_INTEGRATION = S3_DEEL_DATA_INTEG
    file_format = (format_name = sentify_csv_format);

create table if not exists {{ evaluation_scores_table }}
(
    evaluation_id varchar,
    evaluation_score_id varchar,
    criterion_name varchar,
    criterion_group varchar,
    mode varchar,
    is_required varchar,
    max_rating_score varchar,
    is_rating_skipped varchar,
    selected_rating_name varchar,
    selected_rating_score varchar,
    comment varchar,
    selected_root_causes varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp,
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);

create table if not exists {{ evaluations_table }}
(
    evaluation_id varchar,
    ticket_id varchar,
    intryc_ticket_id varchar,
    evaluation_status varchar,
    created_at varchar,
    updated_at varchar,
    completed_at varchar,
    last_edited_at varchar,
    scorecard_name varchar,
    category_name varchar,
    workload_name varchar,
    scorecard_pass_rate varchar,
    value varchar,
    reason varchar,
    score_rate varchar,
    comment varchar,
    evaluator_name varchar,
    evaluator_email varchar,
    reviewee_name varchar,
    reviewee_email varchar,
    duration_seconds varchar,
    sampling_rule_name varchar,
    completed_evaluation_status varchar,
    help_desk varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp,
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);

create table if not exists {{ disputes_table }}
(
    dispute_id varchar,
    evaluation_id varchar,
    ticket_id varchar,
    intryc_ticket_id varchar,
    created_at varchar,
    updated_at varchar,
    submitted_at varchar,
    status varchar,
    outcome varchar,
    disputant_email varchar,
    disputant_name varchar,
    evaluator_email varchar,
    evaluator_name varchar,
    resolved_by_email varchar,
    resolved_by_name varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp,
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);

create table if not exists {{ dispute_score_table }}
(
    dispute_score_id varchar,
    dispute_id varchar,
    criterion_name varchar,
    disputed_rating_score varchar,
    is_disputed_rating_skipped varchar,
    proposed_rating_score varchar,
    is_proposed_rating_skipped varchar,
    status varchar,
    outcome varchar,
    comments varchar,
    disputant_comment varchar,
    resolution_comment varchar,
    disputant_email varchar,
    disputant_name varchar,
    evaluator_email varchar,
    evaluator_name varchar,
    resolved_by_email varchar,
    resolved_by_name varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp,
    metadata_file_last_modified timestamp_ltz,
    metadata_filename varchar,
    metadata_file_row_number varchar
);
