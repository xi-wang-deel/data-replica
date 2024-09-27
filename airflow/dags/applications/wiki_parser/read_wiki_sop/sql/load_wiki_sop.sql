{% from 'vars.jinja' import warehouse_, role_, sop_table with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set sop_table = sop_table | default("placeholder") %}



use role {{ role_ }};
use warehouse {{ warehouse_ }};
use schema dev_raw.api;

create or replace temp table {{ sop_table }}_temp like {{ sop_table }};

insert into {{ sop_table }}_temp
(
    auto_generated_tag_id,
    parent_id,
    tag,
    attributes,
    text,
    page_id,
    unique_id,
    run_id,
    run_timestamp 
)
    select
        $1:tag_id::varchar as auto_generated_tag_id,
        $1:parent_id::varchar as parent_id,
        $1:tag::varchar as tag,
        $1:attributes::variant as attributes,
        $1:text::varchar as text,
        $1:page_id::varchar as page_id,
        auto_generated_tag_id || '||' ||  page_id || '||' || '{{ run_id }}' as unique_id,
        '{{ run_id }}' as run_id,
        current_timestamp as run_timestamp
    from @s3_stage_wiki (pattern => '.*wiki_sop.json')
;

begin transaction;

delete from {{ sop_table }}
where unique_id in (select unique_id from {{ sop_table }}_temp);

insert into {{ sop_table }}
(
    auto_generated_tag_id,
    unique_id,
    parent_id,
    tag,
    attributes,
    text,
    page_id,
    run_id,
    run_timestamp
)
    select
        auto_generated_tag_id,
        unique_id,
        parent_id,
        tag,
        attributes,
        text,
        page_id,
        run_id,
        run_timestamp
    from {{ sop_table }}_temp
;

commit;
