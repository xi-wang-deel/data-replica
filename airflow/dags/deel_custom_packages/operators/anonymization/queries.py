from jinja2 import Template
from typing import Dict


class AnonQueries():
    """
    class for the queries used to fetch data in the anonymization operator
    """
    @staticmethod
    def anon_tables_to_refresh(fivetran_connector: str, raw_db: str) -> str:
        """
        Gets anon tables to operate on (refresh). The query
        - gets all tables synced by a connector. Gets a list of PKs and checks if they have been recently refreshed
        - gets tables that have the {raw_db}.PUBLIC.ANON_POLICY tag on the columns
        - gets the intersection of the two

        Returns the columns
        - table_database
        - schema_name
        - table_name
        - connector_id
        - sync_start
        - primary_keys
        - column_policies
        """
        qry = f"""
        with table_pks as (
            select
                upper(schema_.connector_id) as connector_id,
                upper(schema_.name_in_destination) as schema_name,
                upper(table_.name_in_source) as table_name,
                array_agg(upper(column_.name_in_source)) as primary_keys,
            from raw.data_observability.fivetran_schemas schema_
            join raw.data_observability.fivetran_tables table_ on schema_.id = table_.parent_id
            join raw.data_observability.fivetran_columns column_ on table_.id = column_.parent_id
            where true
            and column_.is_primary_key::boolean = TRUE
            and schema_.connector_id = '{fivetran_connector}'
            group by all
        ),
        sync_start as (
            select
                max(sync_start) last_sync_start
            from raw.fivetran_log_fivetran_platform.fivetran_platform__audit_table
            where true
            and connector_id = '{fivetran_connector}'
        ),
        last_refresh as (
            select
                upper(connector_id) AS connector_id,
                case
                    when schema_name = 'deel' then 'PUBLIC'
                    else upper(schema_name)
                end as schema_name,
                upper(trim(table_name, '"')) table_name,
                max(sync_start) as sync_start
            from raw.fivetran_log_fivetran_platform.fivetran_platform__audit_table
            join sync_start
            where true
            and connector_id = '{fivetran_connector}'
            and sync_start::date = last_sync_start::date
            group by all
        )
        ,anon_policy as (
            select
                object_database as table_database,
                object_schema as schema_name,
                object_name as table_name,
                array_agg(object_construct(column_name, tag_value)) as column_policies
            from table(
                snowflake.account_usage.tag_references_with_lineage(
                    '{raw_db}.PUBLIC.ANON_POLICY'
                )
            )
            where true
            and upper(object_name) not like '%_MAPPING'
            and upper(object_name) not like '%_ANON'
            group by 1,2,3
        )
        ,base as (
            select *
            from last_refresh
            join table_pks using(connector_id, schema_name, table_name)
            join anon_policy using(schema_name, table_name)
        )
        select * from base
        """

        return qry

    @staticmethod
    def pii_and_pk_columns() -> Template:
        """
        Returns the PII columns to be anonymized and the PK columns to be used for joins.
        """
        qry = Template(
            """
            select
                {%- for col in combined_columns %}
                    {%- if col in custom_column_dict %}
                        {{ custom_column_dict[col] }} as {{ col }},
                    {%- else %}
                        main.{{ col }},
                    {%- endif %}
                {%- endfor %}
            from {{ full_table_name }} main
            left join {{ table_mapping }} mapping
                on true
                {%- for col in primary_keys %}
                    and main.{{ col }} = mapping.{{ col }}
                {%- endfor %}
            where
                (main._fivetran_synced > mapping._fivetran_synced or mapping._fivetran_synced is null)
            """
        )

        return qry

    @staticmethod
    def test_queries(**kwargs) -> list[Dict]:
        queries = []
        dups_query = Template(
            """
            select
                (count(1) - count(distinct {{ primary_keys | join(' || ') }})) = 0
            from {{ table_anon }}
            """
        )
        rendered_dups_query = dups_query.render(
            primary_keys=kwargs["primary_keys"],
            table_anon=kwargs["table_anon"],
        )
        queries.append(
            {"query_name": "check duplicates query", "query": rendered_dups_query}
        )

        row_count_query = Template(
            """
            with main as (
                select count(1) main_rowcount from {{ full_table_name }} where not _fivetran_deleted
            ),
            anon as (
                select count(1) anon_rowcount from {{ table_anon }} where not _fivetran_deleted
            )
            select main_rowcount = anon_rowcount
            from main, anon
            """
        )

        rendered_row_count_query = row_count_query.render(
            full_table_name=kwargs["full_table_name"],
            table_anon=kwargs["table_anon"]
        )
        queries.append(
            {"query_name": "check row count query", "query": rendered_row_count_query}
        )

        unique_rid_match_query = Template(
            """
            with main as (
                {% for col in cols_with_policy %}
                    select
                        '{{ col }}' as column_name,
                    {%- if col in custom_column_dict %}
                        count(distinct {{ custom_column_dict[col] }}) as unique_records
                    {%- else %}
                        count(distinct main.{{ col }}) as unique_records
                    {%- endif %}
                from {{ full_table_name }} main
                where
                {%- if col in custom_column_dict %}
                    {{ custom_column_dict[col] }} is not null
                    and {{ custom_column_dict[col] }} != ''
                {%- else %}
                    {{ col }} is not null
                    and {{ col }} != ''
                {%- endif %}
                {% if not loop.last %} union all {% endif %}
                {% endfor %}
            ),
            anon as (
                {% for col in cols_with_policy %}
                    select
                    '{{ col }}' as column_name,
                    count(distinct {{ col }}) as unique_records
                from {{ table_anon }}
                where {{ col }} is not null
                {% if not loop.last %} union all {% endif %}
                {% endfor %}
            )
            select
                booland_agg(main.unique_records = anon.unique_records)
            from main
            join anon
                on main.column_name = anon.column_name
            """
        )
        rendered_unique_rid_match_query = unique_rid_match_query.render(
            cols_with_policy=kwargs["cols_with_policy"],
            full_table_name=kwargs["full_table_name"],
            table_anon=kwargs["table_anon"],
            custom_column_dict=kwargs["custom_column_dict"]
        )
        queries.append(
            {
                "query_name": "match unique RIDs and unhashed value distinct count",
                "query": rendered_unique_rid_match_query
            }
        )

        unique_rid_mapping = Template(
            """
            with base as (
                select
                    rid,
                    source_table,
                    source_column,
                    count(1) freq
                from {{ analytics_rid_mapping }}
                where true
                    and rid is not null
                group by rid, source_table, source_column
            )
            select
                count(1) = 0
            from base
            where freq > 1
            """
        )
        rendered_unique_rid_mapping = unique_rid_mapping.render(
            analytics_rid_mapping=kwargs["analytics_rid_mapping"],
        )
        queries.append(
            {
                "query_name": "check uniqueness of RID in the analytics rid_mapping table",
                "query": rendered_unique_rid_mapping
            }
        )

        return queries
