import pandas as pd
import hashlib as hs
import deel_custom_packages.utils.snowflake_utils as snu

from io import StringIO

from datetime import datetime, timezone

from airflow.hooks.base import BaseHook

from concurrent.futures import ThreadPoolExecutor
from concurrent.futures import as_completed

from deel_custom_packages.utils.aws_utils import S3Interface

from deel_custom_packages.hooks.api.cognism_api_hook import CognismApiHook


class SalesforceSnowflakeEnrichmentHook(BaseHook):
    """
    This is an Airflow Hook responsible for handling the Salesforce data enrichment
    operations, including orchestrating the API calls, querying source data and storing
    it to the desired destination.

    Args:
        cognism_api_host (str): The host of the Cognism enrichment API.
        cognism_api_token (str): The access token to be used to authenticate to the Cognism Enrichment API.
        source_snowflake_database (str): The source Snowflake database to get data to enrich from.
        target_snowflake_database (str): The target Snowflake database to store enriched data to.
        target_snowflake_schema (Optional[str]): The target Snowflake schema to store enriched data to.
                                                 Default: SALESFORCE_ENRICHMENT.
        snowflake_config (dict): A dictionary containin the Snowflake session parameters, as for example
                                 snowflake_role and snowflake_warehouse.

    Returns:
        SalesforceEnrichmentHook: An instance of SalesforceEnrichmentHook
    """

    def __init__(
        self,
        cognism_api_host: str,
        cognism_api_token: str,
        source_snowflake_database: str,
        target_snowflake_database: str,
        snowflake_config: dict,
        target_snowflake_schema: str = "SALESFORCE_ENRICHMENT",
        **kwargs
    ):
        self.s3_interface: S3Interface = S3Interface()

        self.content_hash_salt = "SalesforceSnowflakeEnrichmentHook"

        self.execution_date: str = datetime.now(timezone.utc).strftime("%Y%m%d")

        self.source_snowflake_database: str = source_snowflake_database
        self.target_snowflake_database: str = target_snowflake_database
        self.target_snowflake_schema: str = target_snowflake_schema
        self.snowflake_config = snowflake_config

        self.enriched_accounts_s3_prefix = "enrichment/accounts"
        self.enriched_contacts_s3_prefix = "enrichment/contacts"

        self.search_accounts_s3_prefix = "search/accounts"

        self.cognism_api_hook = CognismApiHook(
            base_url=cognism_api_host,
            api_token=cognism_api_token,
            **kwargs
        )

    def __get_data_schema(self, stage_prefix: str) -> dict:
        """
        This function is responsible for calling Snowflake to Infer the
        staging files schema to be used to build the tables' structure
        as well as to add new columns to the target tables.

        Args:
            stage_prefix (str): The prefix of the Snowflake stage from where you want to infer schema.

        Returns:
            dict: A dictionary containing the table columns, where the key is the column name and
                  the value is the column type.
        """

        try:

            infer_schema_statement = f"""
                -- Airflow.SalesforceSnowflakeEnrichmentHook.__get_data_schema
                select
                    upper(column_name) as column_name,
                    upper(type) as column_type
                from table (
                    infer_schema(
                        location => '@{self.target_snowflake_database}.{self.target_snowflake_schema}.cognism_stage/{stage_prefix}/',
                        file_format => '{self.target_snowflake_database}.{self.target_snowflake_schema}.json_format'
                    )
                )
            """  # noqa: E501

            results = snu.execute_query(
                query=infer_schema_statement,
                returns_results=True,
                role=self.snowflake_config["snowflake_role"],
                warehouse=self.snowflake_config["snowflake_warehouse"]
            )

            return {column['COLUMN_NAME']: column['COLUMN_TYPE'] for column in results}
        except Exception as ex:
            raise RuntimeError(
                f"Error while getting Staging data schema. Details: {ex}."
            )

    def __create_schema_if_not_exists(self) -> bool:
        """
        This function creates the Snowflake Schema if it not exists.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """
        try:
            self.log.info(
                f"Creating Snowflake target schema {self.target_snowflake_database}.{self.target_snowflake_schema}"
                " if it doesn't exist."
            )

            snowflake_create_schema_statement = f"""
                -- Airflow.SalesforceSnowflakeEnrichmentHook.__create_schema_if_not_exists
                create schema if not exists {self.target_snowflake_database}.{self.target_snowflake_schema};
            """

            snu.execute_query(
                query=snowflake_create_schema_statement,
                role=self.snowflake_config["snowflake_role"],
                warehouse=self.snowflake_config["snowflake_warehouse"]
            )
        except Exception as ex:
            raise RuntimeError(
                "Error when creating Snowflake schema "
                f"{self.target_snowflake_database}.{self.target_snowflake_schema}. "
                f"Details: {ex}."
            )

    def __create_target_table_if_not_exists(self, snowflake_table: str, table_columns: dict) -> bool:
        """
        This function is responsible for creating the target Snowflake table if it not exists.

        Args:
            snowflake_table (str): The Snowflake target table name.
            table_columns (dict): The Snowflake target table columns.
        """

        try:

            table_columns_statement = map(lambda column: f"{column[0]} {column[1]}", table_columns.items())
            table_columns_statement = ",".join(table_columns_statement)

            create_table_statement = f"""
                -- Airflow.SalesforceSnowflakeEnrichmentHook.__create_target_table_if_not_exists
                create table if not exists {self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table} (
                    {table_columns_statement}
                )
            """  # noqa: E501

            snu.execute_query(
                query=create_table_statement,
                role=self.snowflake_config["snowflake_role"],
                warehouse=self.snowflake_config["snowflake_warehouse"]
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error when creating target Snowflake table. Details: {ex}."
            )

    def __add_missing_columns(self, snowflake_table: str, staging_columns: dict) -> bool:
        """
        This function adds new columns to the Snowflake target table if a new column is added
        to the dataset.

        Args:
            snowflake_table (str): The name of the target Snowflake table.
            staging_columns (dict): A dictionary containing the stage stored columns schema.

        Returns:
            bool: A boolean value which is true when the operation is successfully executed.
        """

        try:

            get_table_columns_statement = f"""
                -- SalesforceSnowflakeEnrichmentHook.__add_missing_columns
                select
                    column_name,
                    data_type as column_type
                from {self.target_snowflake_database}.information_schema.columns
                where upper(table_name) = '{snowflake_table.upper()}'
                and upper(table_schema) = '{self.target_snowflake_schema.upper()}'
            """

            table_columns_result: list[dict] = snu.execute_query(
                query=get_table_columns_statement,
                returns_results=True,
                role=self.snowflake_config["snowflake_role"],
                warehouse=self.snowflake_config["snowflake_warehouse"]
            )

            tale_columns: dict = {column["COLUMN_NAME"]: column["COLUMN_TYPE"] for column in table_columns_result}

            missing_columns = staging_columns.keys() - tale_columns.keys()

            if len(missing_columns) == 0:
                self.log.info(
                    "There are no columns to add to "
                    f"{self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table}."
                )
                return True

            for column in missing_columns:
                self.log.info(
                    f"Adding Snowflake Column {column} to the Snowflake table "
                    f"{self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table}."
                )

                add_column_statement = f"""
                    -- SalesforceSnowflakeEnrichmentHook.__add_missing_columns
                    alter table {self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table}
                    add column if not exists {column} {staging_columns[column]};
                """

                snu.execute_query(
                    query=add_column_statement,
                    role=self.snowflake_config["snowflake_role"],
                    warehouse=self.snowflake_config["snowflake_warehouse"]
                )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error on adding columns to the table "
                f"{self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table}.  Details: {ex}."
            )

    def __copy_data_into_snowflake_table(
        self,
        snowflake_table: str,
        snowflake_stage: str,
        snowflake_stage_path: str
    ) -> bool:
        """
        This function is responsible for copying the staged data into Snowflake.

        Args:
            snowflake_table (str): The name of the target Snowflake table.
            snowflake_stage (str): The name of the target Snowflake stage.
            snowflake_stage_path (str): The pattern path within the Snowflake stage.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """

        try:
            copy_into_statement = f"""
                -- Airflow.SalesforceSnowflakeEnrichmentHook.__copy_data_into_snowflake_table
                copy into {self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table}
                from @{self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_stage}
                pattern = '.*./{snowflake_stage_path}/.*.json.gz'
                match_by_column_name = CASE_INSENSITIVE;
            """

            snu.execute_query(
                query=copy_into_statement,
                role=self.snowflake_config["snowflake_role"],
                warehouse=self.snowflake_config["snowflake_warehouse"]
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error while copying data to Snowflake. Details: {ex}."
            )

    def __get_cognism_salesforce_accounts_to_enrich(self, fetch_size: int = 100):
        """
        A private function responsible for retrieving the Salesforce
        Accounts to enrich from Snowflake.

        Args:
            fetch_size (int): An integer value containing the amount of records that will be fetched from
                                Snowflake and enriched for each iteration.

        Returns:
            SnowflakeCursor: A context bounded dictionary containing the Salesforce accounts data extracted
                  the given source Snowflake database.
        """

        try:
            self.log.info("Querying Cognism Salesforce Accounts to Enrich from Snowflake.")

            salesforce_accounts_query: str = f"""
                with accounts_to_enrich as (
                    select
                        account_id as "account_id",
                        cognism_id as "cognism_id",
                        account_name as "name",
                        account_website as "website",
                        account_website_domain as "domain",
                        linkedin_url as "linkedinUrl",
                        95 as "minMatchScore" -- minimum match score to accept an enriched record as valid
                    from {self.source_snowflake_database}.dbt_cognism.cognism_account
                ),
                enriched_accounts as (
                    select
                        $1:COGNISM_ID::varchar as cognism_id,
                        $1:UNIQUE_KEY::varchar as unique_key
                    from @{self.target_snowflake_database}.{self.target_snowflake_schema}.cognism_stage
                    (pattern => '.*./enrichment/accounts/enriched/.*.json.gz')
                ),
                content as (
                    select
                        ate."account_id" as unique_key,
                        ate."cognism_id" as cognism_id,
                        object_delete(object_construct(ate.*), 'account_id', 'cognism_id') as input_parameters
                    from accounts_to_enrich as ate
                    left join enriched_accounts as ea
                    on ate."account_id" = ea.unique_key
                    where ea.unique_key is null
                )
                select *
                from content
                where input_parameters != {'{}'}
                order by unique_key
                limit 500000 -- Limiting the number of records to avoid api call limits in a daily basis
            """

            yield from snu.execute_lazy_query(
                snowflake_query=salesforce_accounts_query,
                fetch_size=fetch_size,
                **self.snowflake_config
            )
        except Exception as ex:
            raise RuntimeError(
                f"Error when getting Salesforce accounts to enrich from Snowflake. Details: {ex}."
            )

    def __get_cognism_salesforce_contacts_to_enrich(self, fetch_size: int = 100):
        """
        A private function responsible for retrieving the Salesforce
        contacts to enrich from Snowflake.

        Args:
            fetch_size (int): An integer value containing the amount of records that will be fetched from
                                Snowflake and enriched for each iteration.

        Returns:
            SnowflakeCursor: A context bounded dictionary containing the Salesforce contacts data extracted
                the given source Snowflake database.
        """
        try:
            self.log.info("Querying Cognism Salesforce Accounts to Enrich from Snowflake.")

            salesforce_contacts_query: str = f"""
                with contacts_to_enrich as (
                    select
                        unique_key as "contact_id",
                        cognism_id as "cognism_id",
                        first_name as "firstName",
                        last_name as "lastName",
                        email as "email",
                        linkedin_url as "linkedinUrl",
                        website as "accountWebsite",
                        75 as "minMatchScore" -- minimum match score to accept an enriched record as valid
                    from {self.source_snowflake_database}.dbt_cognism.cognism_account_user
                ),
                enriched_contacts as (
                    select
                        $1:COGNISM_ID::varchar as cognism_id,
                        $1:UNIQUE_KEY::varchar as unique_key
                    from @{self.target_snowflake_database}.{self.target_snowflake_schema}.cognism_stage
                    (pattern => '.*./enrichment/contacts/enriched/.*.json.gz')
                ),
                content as (
                    select
                        cte."contact_id" as unique_key,
                        cte."cognism_id" as cognism_id,
                        object_delete(object_construct(cte.*), 'contact_id', 'cognism_id') as input_parameters
                    from contacts_to_enrich cte
                    left join enriched_contacts ec
                    on cte."contact_id" = ec.unique_key
                    where ec.unique_key is null
                )
                select *
                from content
                where input_parameters != {'{}'}
                order by unique_key
                limit 500000 -- Limiting the number of records to avoid api call limits in a daily basis
            """

            yield from snu.execute_lazy_query(
                snowflake_query=salesforce_contacts_query,
                fetch_size=fetch_size,
                **self.snowflake_config
            )
        except Exception as ex:
            raise RuntimeError(
                f"Error when getting Salesforce contacts to enrich from Snowflake. Details: {ex}."
            )

    def __get_cognism_salesforce_accounts_to_enrich_by_country(self, enrichment_ttl: int = 90, fetch_size: int = 100):
        """
        This function is responsible for retrieving the Salesforce accounts to add the contact
        count measure per country.

        Args:
            enrichment_ttl (int): An integer value containing the number of days that the enrichment data will be valid.
            fetch_size (int): An integer value containing the amount of records that will be fetched from
                              Snowflake and enriched for each iteration.

        Returns:
            SnowflakeCursor: A context bounded dictionary containing the Salesforce accounts data extracted
                the given source Snowflake database.
        """

        try:
            self.log.info(
                "Querying Cognism Salesforce Accounts to Enrich contacts count per Country from Snowflake."
            )

            salesforce_accounts_query = f"""
                with source_accounts as (
                        select
                        account_id as unique_key,
                        cognism_id as account_id,
                        country_name as country_name
                    from {self.source_snowflake_database}.dbt_cognism.cognism_account_country
                    order by cognism_id, country_name
                ),
                enriched_accounts as (
                    select
                        $1:unique_key::varchar as salesforce_account_id,
                        $1:search_criteria:countries::array[0]::varchar AS country_name,
                        max($1:enriched_at::TIMESTAMP_TZ) AS last_enriched_at
                    from @{self.target_snowflake_database}.{self.target_snowflake_schema}.cognism_stage
                    (pattern => '.*./search/accounts/searched/employees_by_country/.*.json.gz')
                    where $1:enrichment_type::varchar = 'SEARCH_EMPLOYEES_BY_COUNTRY'
                    group by 1, 2
                )
                select
                    sa.unique_key,
                    sa.country_name as country,
                    object_construct(
                        'countries', array_construct(sa.country_name),
                        'account', object_construct('ids', array_construct(sa.account_id))
                    ) as search_filters
                from source_accounts sa
                left join enriched_accounts ea on sa.unique_key = ea.salesforce_account_id
                    and sa.country_name = ea.country_name
                where date(ea.last_enriched_at) <= dateadd('DAY', -{enrichment_ttl},  current_date()) -- This rule makes the account to not be enriched within a 90 days period. # noqa: E501
                or ea.last_enriched_at is null
            """

            yield from snu.execute_lazy_query(
                snowflake_query=salesforce_accounts_query,
                fetch_size=fetch_size,
                **self.snowflake_config
            )
        except Exception as ex:
            raise RuntimeError(
                f"Error when getting Salesforce accounts to enrich from Snowflake. Details: {ex}."
            )

    def __get_dataframe_checksum(self, dataframe: pd.DataFrame) -> str:
        """
        This function retrieves a pandas Dataframe checksum to identify unique files
        and make the pipeline idempotent.

        Args:
            dataframe (pd.DataFrame): The pandas dataframe to be hashed.

        Returns:
            str: A string containing the dataframe hashed content.
        """

        if dataframe is None:
            return None

        dataframe_content = f"{dataframe.to_string(index=False).encode()}_{self.content_hash_salt}"

        return hs.sha256(dataframe_content.encode("utf-8")).hexdigest()

    def __send_data_to_s3(
        self,
        df_content: pd.DataFrame,
        s3_prefix: str,
        file_name: str
    ) -> bool:
        """
        This function is responsible for storing ingested data to Snowflake, this data will be later
        loaded to Snowflake through COPY into statements.

        Args:
            df_content (pd.DataFrame): A pandas dataframe containing the enriched data.
            s3_path (str): The S3 Prefix to be used to store the data file.
            file_name (str): The name of the file to be stored to S3.

        Returns:
            bool: Returns a boolean value which is true when the file was successfully uploaded.
        """

        try:
            self.log.info(f"Sending staging data to S3 staging/cognism/{s3_prefix}/{file_name}.")

            content_buffer: StringIO = StringIO()

            dataframe_checksum: str = self.__get_dataframe_checksum(
                dataframe=df_content
            )

            if not dataframe_checksum:
                self.log.warning(
                    "There is no data to send to S3. Skipping data upload."
                )
                return

            df_content.to_json(content_buffer, index=False, orient='records')

            file_name = f"{file_name}_{dataframe_checksum}.json"

            self.s3_interface.write_from_buffer(
                content=content_buffer,
                key_folder=f"staging/cognism/{s3_prefix}",
                file_name=file_name
            )
        except Exception as ex:
            raise RuntimeError(
                f"Erro when uploading file to S3. Details: {ex}."
            )

    def __persist_cognism_data(
        self,
        snowflake_table: str,
        snowflake_stage: str,
        snowflake_stage_prefix: str
    ) -> bool:
        """
        This method is responsible for persisting Cognism enriched data to Snowflake
        in a write only mode using Copy statements.

        Args:
            snowflake_table (str): The name of the target Snowflake table.
            snowflake_stage (str): The name of the target Snowflake stage.
            snowflake_stage_prefix (str): The path of the desired data in the Snowflake Stage.

        Returns:
            bool: A boolean Value which is true when the operation runs successfully.
        """

        try:
            self.log.info("Starting Salesforce Cognism enriched data persistence.")

            staging_schema = self.__get_data_schema(
                stage_prefix=snowflake_stage_prefix
            )

            if len(staging_schema.keys()) == 0:
                self.log.info(
                    "There is no data to persist to "
                    f"{self.target_snowflake_database}.{self.target_snowflake_schema}.{snowflake_table}. "
                    "Skipping data persistence step."
                )
                return True

            self.__create_target_table_if_not_exists(
                snowflake_table=snowflake_table,
                table_columns=staging_schema
            )

            self.__add_missing_columns(
                snowflake_table=snowflake_table,
                staging_columns=staging_schema
            )

            self.__copy_data_into_snowflake_table(
                snowflake_table=snowflake_table,
                snowflake_stage=snowflake_stage,
                snowflake_stage_path=snowflake_stage_prefix
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error when persisting Cognism enriched data to Snowflake. Details: {ex}."
            )

    def enrich_cognism_salesforce_accounts(self, fetch_size: int = 350, max_parallelism: int = 10) -> bool:
        """
        This function is responsible for querying the Salesforce accounts
        to enrich from outbound_integrations.cognism.cognism_account in Snowflake

        Args:
            fetch_size (int): An integer value containing the amount of records that will be fetched from
                              Snowflake and enriched for each iteration.

        Returns:
            bool: A boolean value which is true when the data was processed successfully.
        """

        try:
            accounts_to_enrich_generator = self.__get_cognism_salesforce_accounts_to_enrich(
                fetch_size=fetch_size
            )

            if not accounts_to_enrich_generator:
                self.log.info("There are no Salesforce Cognism accounts to enrich. No data found in Snowflake.")
                return True

            self.__create_schema_if_not_exists()

            for accounts_to_enrich in accounts_to_enrich_generator:

                accounts_with_cognism_id = filter(
                    lambda account: account.get("COGNISM_ID", None) is not None, accounts_to_enrich
                )

                accounts_without_cognism_id = filter(
                    lambda account: account.get("COGNISM_ID", None) is None, accounts_to_enrich
                )

                df_accounts_with_cognism_id = pd.DataFrame(
                    accounts_with_cognism_id, columns=["COGNISM_ID", "UNIQUE_KEY"]
                )

                df_enriched_data, df_enrichment_failures = self.cognism_api_hook.enrich_accounts(
                    objects_to_enrich=accounts_without_cognism_id,
                    max_parallelism=max_parallelism
                )

                if df_enriched_data.shape[0] > 0:
                    df_enriched_data = df_enriched_data[['unique_key', 'id', 'matchScore']]
                    df_enriched_data = df_enriched_data.rename(
                        columns={"unique_key": "UNIQUE_KEY", "id": "COGNISM_ID", "matchScore": "MATCH_SCORE"}
                    )

                df_accounts_to_redeem = pd.concat(
                    [df_enriched_data, df_accounts_with_cognism_id]
                )

                df_accounts_to_redeem = df_accounts_to_redeem.drop_duplicates(
                    subset=["UNIQUE_KEY"]
                )

                if df_accounts_to_redeem.shape[0] == 0:
                    self.log.warning(
                        "There are no cognism ids returned from Snowflake neither from the Enrichment API, "
                        f"skipping accounts enrichment round. Salesforce account users: {len(accounts_to_enrich)}."
                    )

                    continue

                df_redeem_data, df_redeem_failures = self.cognism_api_hook.redeem_accounts(
                    cognism_ids=df_accounts_to_redeem['COGNISM_ID'].to_list()
                )

                if df_redeem_data.shape[0] == 0:
                    self.log.warning(
                        "There is no redeem data returned by the API, "
                        f"skipping accounts enrichment round. Salesforce account users: {len(accounts_to_enrich)}."
                    )

                    continue

                df_redeem_data = df_redeem_data.rename(columns={"unique_key": "UNIQUE_KEY", "id": "COGNISM_ID"})
                df_redeem_data = df_redeem_data.drop(columns=["UNIQUE_KEY"])

                df_enriched_accounts = df_accounts_to_redeem.merge(
                    right=df_redeem_data,
                    on="COGNISM_ID",
                    how="left",
                    suffixes=('', '')
                )

                df_failed_requests = pd.concat([df_redeem_failures,  df_enrichment_failures])

                if df_enriched_accounts.shape[0] > 0:
                    # Added because we might have more than one account with the same cognism_id. E.g. YCombinator
                    df_enriched_accounts.drop_duplicates(
                        subset=["UNIQUE_KEY"],
                        keep="last",
                        inplace=True
                    )

                self.__send_data_to_s3(
                    df_content=df_enriched_accounts,
                    s3_prefix=f"{self.enriched_accounts_s3_prefix}/enriched/{self.execution_date}",
                    file_name="cognism_enriched_salesforce_accounts"
                )

                self.__send_data_to_s3(
                    df_content=df_failed_requests,
                    s3_prefix=f"{self.enriched_accounts_s3_prefix}/failed/{self.execution_date}",
                    file_name="cognism_enrichment_salesforce_accounts_failures"
                )

        except Exception as ex:
            raise RuntimeError(
                f"There was an error during the Cognism Salesforce Accounts Enrichment. Details: {ex}."
            )

        return True

    def enrich_cognism_salesforce_contacts(self, fetch_size: int = 350, max_parallelism: int = 10) -> bool:
        """
        This function is responsible for querying the Salesforce contacts
        to enrich from outbound_integrations.cognism.cognism_account_users in Snowflake

        Args:
            fetch_size (int): An integer value containing the amount of records that will be fetched from
                              Snowflake and enriched for each iteration.

        Returns:
            bool: A boolean value which is true when the data was processed successfully.
        """

        try:
            contacts_to_enrich_generator = self.__get_cognism_salesforce_contacts_to_enrich(
                fetch_size=fetch_size
            )

            if not contacts_to_enrich_generator:
                self.log.info("There are no Salesforce Cognism contacts to enrich. No data found in Snowflake.")
                return True

            self.__create_schema_if_not_exists()

            for contacts_to_enrich in contacts_to_enrich_generator:
                contacts_with_cognism_id = filter(
                    lambda contact: contact.get("COGNISM_ID", None) is not None, contacts_to_enrich
                )

                contacts_without_cognism_id = filter(
                    lambda contact: contact.get("COGNISM_ID", None) is None, contacts_to_enrich
                )

                df_contacts_with_cognism_id = pd.DataFrame(
                    contacts_with_cognism_id, columns=["COGNISM_ID", "UNIQUE_KEY"]
                )

                df_enriched_data, df_enrichment_failures = self.cognism_api_hook.enrich_contacts(
                    objects_to_enrich=contacts_without_cognism_id,
                    max_parallelism=max_parallelism
                )

                if df_enriched_data.shape[0] > 0:
                    df_enriched_data = df_enriched_data[['unique_key', 'redeemId', "matchScore"]]

                    df_enriched_data = df_enriched_data.rename(
                        columns={"unique_key": "UNIQUE_KEY", "redeemId": "COGNISM_ID", "matchScore": "MATCH_SCORE"}
                    )

                df_contacts_to_redeem = pd.concat(
                    [df_enriched_data, df_contacts_with_cognism_id]
                )

                df_contacts_to_redeem = df_contacts_to_redeem.drop_duplicates(
                    subset=["UNIQUE_KEY"]
                )

                if df_contacts_to_redeem.shape[0] == 0:
                    self.log.warning(
                        "There are no cognism ids returned from Snowflake neither from the Enrichment API, "
                        f"skipping contacts enrichment round. Salesforce account users: {len(contacts_to_enrich)}."
                    )

                    continue

                df_redeem_data, df_redeem_failures = self.cognism_api_hook.redeem_contacts(
                    cognism_ids=df_contacts_to_redeem['COGNISM_ID'].to_list()
                )

                if df_redeem_data.shape[0] == 0:
                    self.log.warning(
                        "There is no redeem data returned by the API, "
                        f"skipping accounts enrichment round. Salesforce account users: {len(contacts_to_enrich)}."
                    )

                    continue

                df_redeem_data: pd.DataFrame = df_redeem_data.rename(
                    columns={"unique_key": "UNIQUE_KEY", "redeemId": "COGNISM_ID"}
                )

                df_redeem_data: pd.DataFrame = df_redeem_data.drop(columns=["UNIQUE_KEY"])

                df_enriched_contacts: pd.DataFrame = df_contacts_to_redeem.merge(
                    right=df_redeem_data,
                    on="COGNISM_ID",
                    how="left",
                    suffixes=('', '')
                )

                df_failed_requests = pd.concat([df_redeem_failures,  df_enrichment_failures])

                if df_enriched_contacts.shape[0] > 0:
                    # Added because we might have more than one account with the same cognism_id. E.g. YCombinator
                    df_enriched_contacts.drop_duplicates(
                        subset=["UNIQUE_KEY"],
                        keep="last",
                        inplace=True
                    )

                self.__send_data_to_s3(
                    df_content=df_enriched_contacts,
                    s3_prefix=f"{self.enriched_contacts_s3_prefix}/enriched/{self.execution_date}",
                    file_name="cognism_enriched_salesforce_account_users"
                )

                self.__send_data_to_s3(
                    df_content=df_failed_requests,
                    s3_prefix=f"{self.enriched_contacts_s3_prefix}/failed/{self.execution_date}",
                    file_name="cognism_enrichment_salesforce_account_users_failures"
                )
        except Exception as ex:
            raise RuntimeError(
                f"There was an error during the Cognism Salesforce Contacts Enrichment. Details: {ex}."
            )

        return True

    def enrich_cognism_salesforce_accounts_by_country(self, fetch_size: int = 100) -> bool:
        """
        This function is responsible for enriching the Salesforce accounts adding the contact
        count measure by country.

        Args:
            fetch_size (int): An integer value containing the amount of records that will be fetched from
                              Snowflake and enriched for each iteration.

        Returns:
            bool: A boolean value which is true when the data was processed successfully.
        """

        try:

            accounts_to_enrich_generator = self.__get_cognism_salesforce_accounts_to_enrich_by_country(
                fetch_size=fetch_size
            )

            if not accounts_to_enrich_generator:
                self.log.info("There are no Salesforce Cognism accounts to enrich. No data found in Snowflake.")
                return True

            self.__create_schema_if_not_exists()

            for accounts_to_enrich in accounts_to_enrich_generator:

                df_enriched_data, df_enrichment_failures = self.cognism_api_hook.search_contacts(
                    input_parameters=accounts_to_enrich,
                    enrichment_type="SEARCH_EMPLOYEES_BY_COUNTRY"
                )

                self.__send_data_to_s3(
                    df_content=df_enriched_data,
                    s3_prefix=f"{self.search_accounts_s3_prefix}/searched/employees_by_country/{self.execution_date}",
                    file_name="cognism_enriched_salesforce_account_employees_by_country"
                )

                self.__send_data_to_s3(
                    df_content=df_enrichment_failures,
                    s3_prefix=f"{self.search_accounts_s3_prefix}/failed/employees_by_country/{self.execution_date}",
                    file_name="cognism_enrichment_salesforce_account_employees_by_country_failures"
                )
        except Exception as ex:
            raise RuntimeError(
                f"There was an error during the Cognism Salesforce Accounts by Country Enrichment. Details: {ex}."
            )

        return True

    def persist_cognism_enriched_accounts(self) -> bool:
        """
        This function persists the Cognism API data ingested through and stored in S3
        staging layer to Snowflake through a COPY INTO statement. After executing this
        function the following tables are created: COGNISM_ENRICHED_SALESFORCE_ACCOUNTS,
        and COGNISM_ENRICHMENT_FAILURES.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """

        datasets = [
            {
                "snowflake_stage_prefix": f"{self.enriched_accounts_s3_prefix}/enriched",
                "snowflake_table": "COGNISM_ENRICHED_SALESFORCE_ACCOUNTS"
            },
            {
                "snowflake_stage_prefix": f"{self.enriched_accounts_s3_prefix}/failed",
                "snowflake_table": "COGNISM_ENRICHMENT_FAILURES"
            }
        ]

        with ThreadPoolExecutor(max_workers=3, thread_name_prefix="persist-accounts") as worker:
            self.log.info("Persisting Cognism Salesforce enriched accounts data and metrics.")

            persistence_tasks = [
                worker.submit(
                    self.__persist_cognism_data,
                    snowflake_stage="COGNISM_STAGE",
                    **dataset
                )
                for dataset in datasets
            ]

            for completed_task in as_completed(persistence_tasks):
                if completed_task.exception():
                    raise RuntimeError(
                        f"Error when writing enriched accounts data to Snowflake. Details: {completed_task.exception()}"
                    )

            self.log.info("Cognism Salesforce accounts enriched data was successfully persisted to Snowflake.")

        return True

    def persist_cognism_enriched_contacts(self) -> bool:
        """
        This function persists the Cognism API data ingested through and stored in S3
        staging layer to Snowflake through a COPY INTO statement. After executing this
        function the following tables are created: COGNISM_ENRICHED_SALESFORCE_ACCOUNT_USERS,
        and COGNISM_ENRICHMENT_FAILURES.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """

        datasets = [
            {
                "snowflake_stage_prefix": f"{self.enriched_contacts_s3_prefix}/enriched",
                "snowflake_table": "COGNISM_ENRICHED_SALESFORCE_ACCOUNT_USERS"
            },
            {
                "snowflake_stage_prefix": f"{self.enriched_contacts_s3_prefix}/failed",
                "snowflake_table": "COGNISM_ENRICHMENT_FAILURES"
            }
        ]

        with ThreadPoolExecutor(max_workers=3, thread_name_prefix="persist-contacts") as worker:
            self.log.info("Persisting Cognism Salesforce enriched contacts data and metrics.")

            persistence_tasks = [
                worker.submit(
                    self.__persist_cognism_data,
                    snowflake_stage="COGNISM_STAGE",
                    **dataset
                )
                for dataset in datasets
            ]

            for completed_task in as_completed(persistence_tasks):
                if completed_task.exception():
                    raise RuntimeError(
                        f"Error when writing enriched contacts data to Snowflake. Details: {completed_task.exception()}"
                    )

            self.log.info("Cognism Salesforce contacts enriched data was successfully persisted to Snowflake.")

        return True

    def persist_cognism_search_contacts(self) -> bool:
        """
        This function persists the Cognism API data ingested through and stored in S3
        staging layer to Snowflake through a COPY INTO statement. After executing this
        function the following tables are created: COGNISM_SEARCHING_RESULTS,
        and COGNISM_ENRICHMENT_FAILURES.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """

        datasets = [
            {
                "snowflake_stage_prefix": f"{self.search_accounts_s3_prefix}/searched/employees_by_country",
                "snowflake_table": "COGNISM_SEARCHING_RESULTS"
            },
            {
                "snowflake_stage_prefix": f"{self.enriched_contacts_s3_prefix}/failed/employees_by_country",
                "snowflake_table": "COGNISM_SEARCH_FAILURES"
            }
        ]

        with ThreadPoolExecutor(max_workers=3, thread_name_prefix="persist-search-contacts") as worker:
            self.log.info("Persisting Cognism Salesforce enriched contacts data and metrics.")

            persistence_tasks = [
                worker.submit(
                    self.__persist_cognism_data,
                    snowflake_stage="COGNISM_STAGE",
                    **dataset
                )
                for dataset in datasets
            ]

            for completed_task in as_completed(persistence_tasks):
                if completed_task.exception():
                    raise RuntimeError(
                        f"Error when writing enriched contacts data to Snowflake. Details: {completed_task.exception()}"
                    )

            self.log.info("Cognism Salesforce contacts enriched data was successfully persisted to Snowflake.")

        return True
