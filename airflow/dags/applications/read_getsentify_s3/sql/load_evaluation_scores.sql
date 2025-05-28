{% from 'vars.jinja' import run_id, stage_, evaluation_scores_table, warehouse_, days, force_load, temp_evaluation_scores_table with context %}
{% set stage_ = stage_ | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}
{% set table_ = evaluation_scores_table | default("placeholder") %}
{% set force_load = force_load | default("placeholder") %}
{% set days = days | default("placeholder") %}
{% set temp_table = temp_evaluation_scores_table | default("placeholder") %}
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
        evaluation_id,
        evaluation_score_id,
        criterion_name,
        criterion_group,
        mode,
        is_required,
        max_rating_score,
        is_rating_skipped,
        selected_rating_name,
        selected_rating_score,
        comment,
        selected_root_causes,
        run_id,
        run_timestamp,
        metadata_file_last_modified,
        metadata_filename,
        metadata_file_row_number
    )
    from
    (
        select
            $1 as evaluation_id,
            $2 as evaluation_score_id,
            $3 as criterion_name,
            $4 as criterion_group,
            $5 as mode,
            $6 as is_required,
            $7 as max_rating_score,
            $8 as is_rating_skipped,
            $9 as selected_rating_name,
            $10 as selected_rating_score,
            $11 as comment,
            $12 as selected_root_causes,
            '{{ run_id }}' as run_id,
            current_timestamp as run_timestamp,
            metadata$file_last_modified as metadata_file_last_modified,
            metadata$filename as metadata_filename,
            metadata$file_row_number as metadata_file_row_number
        from
            @{{ stage_ }} (pattern => '.*evaluation-scores.*{{ day }}.*.csv')
    )
    {% if force_load %}
        force = true
    {% endif %}
    ;
    insert into {{ temp_table }}
    select object_construct_keep_null(*)
    from table(result_scan(last_query_id()));
{% endfor %}
commit;
-- The sensor can only inspect the first cell of the first row of this last query
select * from {{ temp_table }}
where data <> object_construct('status', 'Copy executed with 0 files processed.');