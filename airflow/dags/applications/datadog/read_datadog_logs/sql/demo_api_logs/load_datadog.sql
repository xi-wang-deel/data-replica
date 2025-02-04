{% from 'vars.jinja' import stage_, datadog_table, warehouse_, role_, database_, schema_, days, force_load with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set role_ = role_ | default("placeholder") %}
{% set database_ = database_ | default("placeholder") %}
{% set schema_ = schema_ | default("placeholder") %}

{% set stage_ = stage_ | default("placeholder") %}
{% set table_ = datadog_table | default("placeholder") %}
{% set days_ = days | default("placeholder") %}
{% set force_load = force_load | default("placeholder") %}

use role {{ role_ }};
use warehouse {{ warehouse_ }};
use schema {{ database_ }}.{{ schema_ }};

begin transaction;

{% set is_empty %}
    select case when count(*) > 0 then false else true end
    from {{ table_ }}
{% endset %}


{% if is_empty == true %}
    copy into {{ table_ }} from (
        select
            $1::VARIANT                             as log_record,
            metadata$filename::varchar              as _log_file_name,
            metadata$file_row_number::integer       as _log_file_record_row_number,
            metadata$file_last_modified::timestamp  as _log_file_last_modified_timestamp,
            current_timestamp::timestamp            as _ingestion_timestamp
        from @{{ stage_ }}
    );
{% else %}

    {% for day in days %}

        {% if force_load %}
            delete from {{ table_ }} where _log_file_name like '%{{ day }}%';
        {% endif %}

        copy into {{ table_ }} from (
            select
                $1::VARIANT                             as _log_document,
                metadata$filename::varchar              as _log_file_name,
                metadata$file_row_number::integer       as _log_file_record_row_number,
                metadata$file_last_modified::timestamp  as _log_file_last_modified_timestamp,
                current_timestamp::timestamp            as _ingestion_timestamp
            from @{{ stage_ }} (pattern => '.*demo_backend-service_{{ day }}.*.log')
        )

        {% if force_load %}
            force = true;
        {% else %}
            ;
        {% endif %}

    {% endfor %}

{% endif %}

commit;
