{% from 'vars.jinja' import run_id, stage_, evaluations_table, warehouse_, days, force_load, temp_evaluations_table with context %}
{% set stage_ = stage_ | default("placeholder") %}
{% set run_id = run_id | default("placeholder") %}
{% set table_ = evaluations_table | default("placeholder") %}
{% set force_load = force_load | default("placeholder") %}
{% set days = days | default("placeholder") %}
{% set temp_table = temp_evaluations_table | default("placeholder") %}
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
        ticket_id,
        intryc_ticket_id,
        evaluation_status,
        created_at,
        updated_at,
        completed_at,
        last_edited_at,
        scorecard_name,
        category_name,
        workload_name,
        scorecard_pass_rate,
        value,
        reason,
        score_rate,
        comment,
        evaluator_name,
        evaluator_email,
        reviewee_name,
        reviewee_email,
        duration_seconds,
        sampling_rule_name,
        completed_evaluation_status,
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
            $2 as ticket_id,
            $3 as intryc_ticket_id,
            $4 as evaluation_status,
            $5 as created_at,
            $6 as updated_at,
            $7 as completed_at,
            $8 as last_edited_at,
            $9 as scorecard_name,
            $10 as category_name,
            $11 as workload_name,
            $12 as scorecard_pass_rate,
            $13 as value,
            $14 as reason,
            $15 as score_rate,
            $16 as comment,
            $17 as evaluator_name,
            $18 as evaluator_email,
            $19 as reviewee_name,
            $20 as reviewee_email,
            $21 as duration_seconds,
            $22 as sampling_rule_name,
            $23 as completed_evaluation_status,
            '{{ run_id }}' as run_id,
            current_timestamp as run_timestamp,
            metadata$file_last_modified as metadata_file_last_modified,
            metadata$filename as metadata_filename,
            metadata$file_row_number as metadata_file_row_number
        from
            @{{ stage_ }} (pattern => '.*evaluations.*{{ day }}.*.csv')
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
