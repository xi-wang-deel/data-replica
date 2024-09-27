{% from 'vars.jinja' import warehouse_,role_ ,sop_table , sop_recent_view with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set sop_table = sop_table | default("placeholder") %}
{% set sop_recent_view = sop_recent_view | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
use schema raw.api;

CREATE FILE FORMAT if not exists wiki_json_format
  TYPE = json
  date_format = 'YYYY-MM-DD'
  COMPRESSION = none;

create stage if not exists raw.api.s3_stage_wiki
    url = 's3://deel-data/staging/wiki'
    file_format = wiki_json_format
    storage_integration = S3_DEEL_DATA_INTEG
    ;


create table if not exists {{ sop_table }}
(
    unique_id varchar,
    parent_id varchar,
    tag varchar,
    attributes VARIANT,
    text varchar,
    type varchar,
    page_id varchar,
    auto_generated_tag_id varchar,
    run_id varchar,
    run_timestamp timestamp_ltz default current_timestamp()
)
cluster by (page_id, run_timestamp::date)
;

create or replace view {{ sop_recent_view }} as
select
    unique_id,
    parent_id,
    tag,
    attributes,
    text,
    type,
    page_id,
    auto_generated_tag_id,
    run_id,
    run_timestamp
from {{ sop_table }}
qualify row_number() over (partition by unique_id order by run_timestamp desc) = 1;
