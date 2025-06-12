{% from 'vars.jinja' import run_id, stage_, dispute_score_table, warehouse_, days, force_load, temp_dispute_scores_table with context %}
{% set stage_ = stage_ | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}
{% set table_ = dispute_score_table | default("placeholder") %}
{% set force_load = force_load | default("placeholder") %}
{% set days = days | default("placeholder") %}
{% set temp_table = temp_dispute_scores_table | default("placeholder") %}
{% set warehouse_ = warehouse_ | default("placeholder") %}
use role loader;
use warehouse {{ warehouse_ }};
use schema raw.api;
create temporary table {{ temp_table }} (data variant);
begin transaction;
{% for day in days %}
    {% if force_load %}
        delete from {{ table_ }} where metadata_filename like '%{{ day }}%';
    {% endif %}
    copy into {{ table_ }} (
        dispute_score_id,
        dispute_id,
        criterion_name,
        disputed_rating_score,
        is_disputed_rating_skipped,
        proposed_rating_score,
        is_proposed_rating_skipped,
        status,
        outcome,
        comments,
        disputant_comment,
        resolution_comment,
        disputant_email,
        disputant_name,
        evaluator_email,
        evaluator_name,
        resolved_by_email,
        resolved_by_name,
        run_id,
        run_timestamp,
        metadata_file_last_modified,
        metadata_filename,
        metadata_file_row_number
    )
    from
    (
        select
            $1 as dispute_score_id,
            $2 as dispute_id,
            $3 as criterion_name,
            $4 as disputed_rating_score,
            $5 as is_disputed_rating_skipped,
            $6 as proposed_rating_score,
            $7 as is_proposed_rating_skipped,
            $8 as status,
            $9 as outcome,
            $10 as comments,
            $11 as disputant_comment,
            $12 as resolution_comment,
            $13 as disputant_email,
            $14 as disputant_name,
            $15 as evaluator_email,
            $16 as evaluator_name,
            $17 as resolved_by_email,
            $18 as resolved_by_name,
            '{{ run_id }}' as run_id,
            current_timestamp as run_timestamp,
            metadata$file_last_modified as metadata_file_last_modified,
            metadata$filename as metadata_filename,
            metadata$file_row_number as metadata_file_row_number
        from
            @{{ stage_ }} (pattern => '.*dispute-scores.*{{ day }}.*.csv')
    )
    {% if force_load %}
        force = true;
    {% else %}
        ;
    {% endif %}
    insert into {{ temp_table }}
    select object_construct_keep_null(*)
    from table(result_scan(last_query_id()));
{% endfor %}
commit;
-- The sensor can only inspect the first cell of the first row of this last query
select * from {{ temp_table }}
where data != object_construct('status', 'Copy executed with 0 files processed.');
