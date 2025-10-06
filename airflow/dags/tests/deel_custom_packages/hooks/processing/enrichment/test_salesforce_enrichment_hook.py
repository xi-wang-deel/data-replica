import unittest

from unittest.mock import patch

from deel_custom_packages.hooks.processing.enrichment.salesforce_enrichment_hook import (
    SalesforceSnowflakeEnrichmentHook
)

from deel_custom_packages.hooks.api.cognism_api_hook import CognismApiHook


class TestSalesforceSnowflakeEnrichmentHook(unittest.TestCase):
    """
    Deel SalesforceSnowflakeEnrichmentHook Unit Tests Class.
    """

    def setUp(self):
        """
        This function configures the SalesforceSnowflakeEnrichmentHook test suite.
        """

        self.cognism_api_token = "cognism-api-access-token"
        self.cognism_api_host = "https://cognism.api.unit.testing"

        self.source_snowflake_database = "UNIT_SNOWFLAKE_OUTBOUND_DB"
        self.target_snowflake_database = "UNIT_SNOWFLAKE_RAW_DB"
        self.target_snowflake_schema = "UNIT_SNOWFLAKE_SCHEMA"
        self.snowflake_config = {
            "snowflake_role": "UNIT_TESTS",
            "snowflake_warehouse": "UNIT_TESTS"
        }

        self.salesforce_enrichment_hook = SalesforceSnowflakeEnrichmentHook(
            cognism_api_host=self.cognism_api_host,
            cognism_api_token=self.cognism_api_token,
            source_snowflake_database=self.source_snowflake_database,
            target_snowflake_database=self.target_snowflake_database,
            target_snowflake_schema=self.target_snowflake_schema,
            snowflake_config=self.snowflake_config
        )

    def get_accounts_to_search_by_country(self):
        """
        This method returns a list of mock values of salesforce
        accounts to be searched by country.
        """

        return [
            {
                "UNIQUE_KEY": "some-unique-key-company-1",
                "SEARCH_FILTERS": {
                    "countries": ["United States"],
                    "account": {
                        "ids": ["some-account-id-1"],
                    }
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key-company-2",
                "SEARCH_FILTERS": {
                    "countries": ["Brazil"],
                    "account": {
                        "ids": ["some-account-id-2"],
                    }
                }
            }
        ]

    def get_accounts_to_enrich(self):
        """
        This method returns a list of mock values of salesforce
        accounts to be enriched. One has cognism id and the other
        doesn't.
        """

        return [
            [
                {
                    "COGNISM_ID": None,
                    "UNIQUE_KEY": "some-unique-key-company-1",
                    "INPUT_PARAMETERS": {
                        "name": "account-name",
                        "linkedinUrl": "https://linkedin.com/xyz-company-linkedin",
                        "website": "www.xyz.com",
                        "domain": "xyz.com",
                    }
                },
                {
                    "COGNISM_ID": "cognism-id",
                    "UNIQUE_KEY": "some-unique-key-company-1",
                    "INPUT_PARAMETERS": {
                        "name": "account-name",
                        "linkedinUrl": "https://linkedin.com/xyz-company-linkedin",
                        "website": "www.xyz.com",
                        "domain": "xyz.com",
                    }
                }
            ],
            [
                {
                    "COGNISM_ID": "cognism-id",
                    "UNIQUE_KEY": "some-unique-key-company-2",
                    "INPUT_PARAMETERS": {
                        "name": "account-name",
                        "linkedinUrl": "https://linkedin.com/acme-company-linkedin",
                        "website": "www.acme.com",
                        "domain": "acme.com",
                    }
                }
            ],
            [
                {
                    "COGNISM_ID": None,
                    "UNIQUE_KEY": "some-unique-key-company-2",
                    "INPUT_PARAMETERS": {
                        "name": "account-name",
                        "linkedinUrl": "https://linkedin.com/acme-company-linkedin",
                        "website": "www.acme.com",
                        "domain": "acme.com",
                    }
                }
            ]
        ]

    def get_contacts_to_enrich(self):
        """
        This method returns a list of mock values of salesforce
        accounts to be enriched. One has cognism id and the other
        doesn't.
        """

        return [
            [
                {
                    "COGNISM_ID": None,
                    "UNIQUE_KEY": "some-unique-key-contact-1",
                    "INPUT_PARAMETERS": {
                        "linkedinUrl": "https://linkedin.com/john-doe",
                        "firstName": "John",
                        "lastName": "Doe",
                        "email": "john.doe@mail.com",
                        "accountWebsite": "account_website.com"
                    }
                },
                {
                    "COGNISM_ID": "some-id",
                    "UNIQUE_KEY": "some-unique-key-contact-2",
                    "INPUT_PARAMETERS": {
                        "linkedinUrl": "https://linkedin.com/jane-doe",
                        "firstName": "Jane",
                        "lastName": "Doe",
                        "email": "jane.doe@mail.com",
                        "accountWebsite": "account_website.com"
                    }
                }
            ],
            [
                {
                    "COGNISM_ID": "some-id",
                    "UNIQUE_KEY": "some-unique-key-contact-2",
                    "INPUT_PARAMETERS": {
                        "linkedinUrl": "https://linkedin.com/Texas-cowboy",
                        "firstName": "Texas",
                        "lastName": "Cowboy",
                        "email": "texas.cowboy@mail.com",
                        "accountWebsite": "account_website.com"
                    }
                }
            ],
            [
                {
                    "COGNISM_ID": None,
                    "UNIQUE_KEY": "some-unique-key-contact-2",
                    "INPUT_PARAMETERS": {
                        "linkedinUrl": "https://linkedin.com/Joao-doe",
                        "firstName": "Joao",
                        "lastName": "Doe",
                        "email": "joao.doe@mail.com",
                        "accountWebsite": "account_website.com"
                    }
                }
            ]
        ]

    def get_account_redeem_api_success_api_result(self):
        """
        Return a mock result for /api/search/account/redeem
        endpoint.
        """

        return {
            "totalResults": 2,
            "results": [
                {
                    "name": "ACME Company",
                    "id": "some-company-id",
                    "website": "www.acme.com",
                    "employees": 20
                },
                {
                    "name": "XYZ Company",
                    "id": "some-company-id",
                    "website": "www.xyz.com",
                    "employees": 30
                }
            ]
        }

    def get_contact_redeem_api_success_api_result(self):
        """
        Return a mock result for /api/search/contact/redeem
        endpoint.
        """

        return {
            "totalResults": 2,
            "results": [
                {
                    "firstName": "John",
                    "lastName": "Doe",
                    "jobTitle": "Senior Data Engineer",
                    "redeemId": "some-redeem-id",
                    "account": {
                        "id": "some-account-id",
                        "employees": 20
                    }
                },
                {
                    "firstName": "Jane",
                    "lastName": "Doe",
                    "jobTitle": "Engineering Director",
                    "account": {
                        "id": "some-account-id",
                        "employees": 20
                    }
                }
            ]
        }

    def get_account_enrich_success_match_api_result(self):
        """
        Return a mock result for /api/search/account/enrich
        endpoint.
        """

        return {
            "matchScore": 100,
            "results": [
                {
                    "name": "some-company",
                    "id": "some-company-id",
                    "hasOfficePhoneNumbers": False,
                    "hasHqPhoneNumbers": False,
                    "hasHiringEvent": True
                }
            ]
        }

    def get_account_enrich_not_match_api_result(self):
        """
        Return a mock result for /api/search/account/enrich
        endpoint.
        """

        return {
            "matchScore": 0,
            "results": []
        }

    def get_contact_enrich_not_match_api_result(self):
        """
        Return a mock result for /api/search/contact/enrich
        endpoint.
        """

        return {
            "matchScore": 0,
            "results": []
        }

    def get_empty_contact_search_api_result(self):
        """
        Return a mock result for /api/search/contact
        endpoint with no results.
        """

        return {
            "lastReturnedKey": "",
            "totalResults": 0,
            "results": []
        }

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_data_schema")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_target_table_if_not_exists")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__add_missing_columns")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__copy_data_into_snowflake_table")  # noqa: E501
    def test_empty_staging_persist_cognism_enriched_data(
        self,
        mock_copy_data_into_snowflake_table,
        mock_add_missing_columns,
        mock_create_target_table_if_not_exists,
        mock_get_data_schema
    ):
        """
        Test if the perist cognism data methods are working as expected when there is no
        data in the Snowflake stage.
        """

        mock_copy_data_into_snowflake_table.return_value = True
        mock_add_missing_columns.return_value = True
        mock_create_target_table_if_not_exists.return_value = True

        mock_get_data_schema.return_value = {}

        persist_cognism_enriched_data_function = getattr(
            self.salesforce_enrichment_hook, "_SalesforceSnowflakeEnrichmentHook__persist_cognism_data"
        )

        persist_cognism_enriched_data_function(
            snowflake_table="",
            snowflake_stage="",
            snowflake_stage_prefix=""
        )

        self.assertEqual(mock_copy_data_into_snowflake_table.call_count, 0)
        self.assertEqual(mock_add_missing_columns.call_count, 0)
        self.assertEqual(mock_create_target_table_if_not_exists.call_count, 0)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_data_schema")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_target_table_if_not_exists")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__add_missing_columns")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__copy_data_into_snowflake_table")  # noqa: E501
    def test_persist_cognism_enriched_data(
        self,
        mock_copy_data_into_snowflake_table,
        mock_add_missing_columns,
        mock_create_target_table_if_not_exists,
        mock_get_data_schema
    ):
        """
        Test if the perist cognism data methods are working as expected when there is
        data in the Snowflake stage.
        """

        mock_copy_data_into_snowflake_table.return_value = True
        mock_add_missing_columns.return_value = True
        mock_create_target_table_if_not_exists.return_value = True

        mock_get_data_schema.return_value = {"COLUMN": "TYPE"}

        persist_cognism_enriched_data_function = getattr(
            self.salesforce_enrichment_hook, "_SalesforceSnowflakeEnrichmentHook__persist_cognism_data"
        )

        persist_cognism_enriched_data_function(
            snowflake_table="",
            snowflake_stage="",
            snowflake_stage_prefix=""
        )

        self.assertEqual(mock_copy_data_into_snowflake_table.call_count, 1)
        self.assertEqual(mock_add_missing_columns.call_count, 1)
        self.assertEqual(mock_create_target_table_if_not_exists.call_count, 1)

    @patch("deel_custom_packages.hooks.processing.enrichment.salesforce_enrichment_hook.snu")
    def test_no_columns_to_add_add_missing_columns(self, mock_execute_query):
        """
        Test if the add missing columns function is iterating corretly to
        add new columns to the Snowflake tables.
        """

        mock_staging_columns = {
            "COLUMN_A": "VARCHAR",
            "COLUMN_B": "INTEGER"
        }

        mock_snowflake_table_columns_value = [
            {
                "COLUMN_NAME": "COLUMN_A",
                "COLUMN_TYPE": "VARCHAR"
            },
            {
                "COLUMN_NAME": "COLUMN_B",
                "COLUMN_TYPE": "INTEGER"
            }
        ]

        mock_execute_query.execute_query.side_effect = [
            mock_snowflake_table_columns_value
        ]

        add_add_missing_columns_function = getattr(
            self.salesforce_enrichment_hook, "_SalesforceSnowflakeEnrichmentHook__add_missing_columns"
        )

        result = add_add_missing_columns_function(
            snowflake_table="",
            staging_columns=mock_staging_columns
        )

        self.assertEqual(mock_execute_query.execute_query.call_count, 1)
        self.assertEqual(result, True)

    @patch("deel_custom_packages.hooks.processing.enrichment.salesforce_enrichment_hook.snu")
    def test_two_columns_to_add_missing_columns(self, mock_execute_query):
        """
        Test if the add missing columns function is iterating corretly to
        add new columns to the Snowflake tables.
        """

        mock_staging_columns = {
            "COLUMN_A": "VARCHAR",
            "COLUMN_B": "INTEGER",
            "COLUMN_C": "VARCHAR",
            "COLUMN_D": "BOOLEAN"
        }

        mock_snowflake_table_columns_value = [
            {
                "COLUMN_NAME": "COLUMN_A",
                "COLUMN_TYPE": "VARCHAR"
            },
            {
                "COLUMN_NAME": "COLUMN_B",
                "COLUMN_TYPE": "INTEGER"
            }
        ]

        mock_execute_query.execute_query.side_effect = [
            mock_snowflake_table_columns_value,
            True,
            True
        ]

        add_add_missing_columns_function = getattr(
            self.salesforce_enrichment_hook, "_SalesforceSnowflakeEnrichmentHook__add_missing_columns"
        )

        result = add_add_missing_columns_function(
            snowflake_table="",
            staging_columns=mock_staging_columns
        )

        self.assertEqual(mock_execute_query.execute_query.call_count, 3)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_accounts_to_enrich")  # noqa: E501
    def test_empty_enrich_cognism_salesforce_accounts(self, mock_accounts_to_enrich):
        """
        Test if enrich salesforce accounts is working properly
        for when no values are returned by the accounts to enrich query.
        """

        mock_accounts_to_enrich.return_value = None

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_accounts()

        self.assertEqual(mock_accounts_to_enrich.call_count, 1)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_accounts_to_enrich")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")  # noqa: E501
    @patch.object(CognismApiHook, "post")
    def test_no_data_to_redeem_enrich_cognism_salesforce_accounts(
        self,
        mock_cognism_post,
        mocksend_data_to_s3,
        mock_create_schema,
        mock_accounts_to_enrich
    ):
        """
        Test if the enrich_cognism_salesforce_accounts is working properly
        for successfully returned accounts to enrich.
        """

        mock_accounts_to_enrich_without_cognism_id = [
            [
                {
                    "COGNISM_ID": None,
                    "UNIQUE_KEY": "some-unique-key-company-1",
                    "INPUT_PARAMETERS": {
                        "linkedinUrl": "https://linkedin.com/xyz-company-linkedin",
                        "website": "www.xyz.com",
                        "domain": "xyz.com",
                    }
                }
            ]
        ]

        mock_enrich_account_post_values = self.get_account_enrich_not_match_api_result()
        mock_accounts_to_enrich_values = mock_accounts_to_enrich_without_cognism_id

        mock_accounts_to_enrich.return_value = mock_accounts_to_enrich_values
        mock_cognism_post.return_value = mock_enrich_account_post_values
        mock_create_schema.return_value = True

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_accounts()

        self.assertEqual(mocksend_data_to_s3.call_count, 0)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_accounts_to_enrich")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")
    @patch.object(CognismApiHook, "post")
    def test_no_data_from_enrichment_api_enrich_cognism_salesforce_accounts(
        self,
        mock_cognism_post,
        mocksend_data_to_s3,
        mock_create_schema,
        mock_accounts_to_enrich
    ):
        """
        Test if the enrich_cognism_salesforce_accounts is working properly
        for successfully returned accounts to enrich.
        """

        mock_enrich_account_post_values = self.get_account_enrich_not_match_api_result()
        mock_redeem_post_values = self.get_account_redeem_api_success_api_result()
        mock_accounts_to_enrich_values = self.get_accounts_to_enrich()

        mock_accounts_to_enrich.return_value = mock_accounts_to_enrich_values
        mock_create_schema.return_value = True

        mock_cognism_post.side_effect = [
            mock_enrich_account_post_values,
            mock_redeem_post_values,
            mock_redeem_post_values,
            mock_enrich_account_post_values,
            mock_redeem_post_values
        ]

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_accounts()

        self.assertEqual(mocksend_data_to_s3.call_count, 4)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_contacts_to_enrich")  # noqa: E501
    def test_empty_enrich_cognism_salesforce_contacts(self, mock_contacts_to_enrich):
        """
        Test if enrich salesforce contacts is working properly
        for when no values are returned by the contacts to enrich query.
        """

        mock_contacts_to_enrich.return_value = None

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_contacts()

        self.assertEqual(mock_contacts_to_enrich.call_count, 1)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_contacts_to_enrich")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")
    @patch.object(CognismApiHook, "post")
    def test_no_data_to_redeem_enrich_cognism_salesforce_contacts(
        self,
        mock_cognism_post,
        mocksend_data_to_s3,
        mock_create_schema,
        mock_contacts_to_enrich
    ):
        """
        Test if the contacts is working properly
        for successfully returned contacts to enrich.
        """

        mock_contacts_to_enrich_without_cognism_id = [
            [
                {
                    "COGNISM_ID": None,
                    "UNIQUE_KEY": "some-unique-key-company-1",
                    "INPUT_PARAMETERS": {
                        "linkedinUrl": "https://linkedin.com/john-doe",
                        "firstName": "John",
                        "lastName": "Doe",
                        "email": "john.doe@mail.com"
                    }
                }
            ]
        ]

        mock_enrich_contacts_post_values = self.get_account_enrich_not_match_api_result()
        mock_contacts_to_enrich_values = mock_contacts_to_enrich_without_cognism_id

        mock_contacts_to_enrich.return_value = mock_contacts_to_enrich_values
        mock_cognism_post.return_value = mock_enrich_contacts_post_values
        mock_create_schema.return_value = True

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_contacts()

        self.assertEqual(mocksend_data_to_s3.call_count, 0)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_contacts_to_enrich")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")
    @patch.object(CognismApiHook, "post")
    def test_no_data_from_enrichment_api_enrich_cognism_salesforce_contacts(
        self,
        mock_cognism_post,
        mocksend_data_to_s3,
        mock_create_schema,
        mock_contacts_to_enrich
    ):
        """
        Test if the enrich_cognism_salesforce_contacts is working properly
        for successfully returned contacts to enrich.
        """

        mock_enrich_account_post_values = self.get_contact_enrich_not_match_api_result()
        mock_redeem_post_values = self.get_contact_redeem_api_success_api_result()
        mock_contacts_to_enrich_values = self.get_contacts_to_enrich()

        mock_contacts_to_enrich.return_value = mock_contacts_to_enrich_values
        mock_create_schema.return_value = True

        mock_cognism_post.side_effect = [
            mock_enrich_account_post_values,
            mock_redeem_post_values,
            mock_redeem_post_values,
            mock_enrich_account_post_values,
            mock_redeem_post_values
        ]

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_contacts()

        self.assertEqual(mocksend_data_to_s3.call_count, 4)
        self.assertEqual(result, True)

    @patch.object(
        SalesforceSnowflakeEnrichmentHook,
        "_SalesforceSnowflakeEnrichmentHook__persist_cognism_data"
    )
    def test_persist_cognism_enriched_accounts(self, mock_persist_cognism_enriched_data):
        """
        Test if the persist_cognism_enriched_accounts function
        works as expected for succefully ingested data workflow.
        """

        mock_persist_cognism_enriched_data.return_value = True

        self.salesforce_enrichment_hook.persist_cognism_enriched_accounts()

        self.assertEqual(mock_persist_cognism_enriched_data.call_count, 2)

    @patch.object(
        SalesforceSnowflakeEnrichmentHook,
        "_SalesforceSnowflakeEnrichmentHook__persist_cognism_data"
    )
    def test_persist_cognism_enriched_contacts(self, mock_persist_cognism_enriched_data):
        """
        Test if the persist_cognism_enriched_contacts function
        works as expected for succefully ingested data workflow.
        """

        mock_persist_cognism_enriched_data.return_value = True

        self.salesforce_enrichment_hook.persist_cognism_enriched_contacts()

        self.assertEqual(mock_persist_cognism_enriched_data.call_count, 2)

    @patch.object(
        SalesforceSnowflakeEnrichmentHook,
        "_SalesforceSnowflakeEnrichmentHook__persist_cognism_data"
    )
    def test_persist_cognism_search_contacts(self, mock_persist_cognism_data):
        """
        Test if the persist_cognism_search_contacts function
        works as expected for succefully ingested data workflow.
        """

        mock_persist_cognism_data.return_value = True

        self.salesforce_enrichment_hook.persist_cognism_search_contacts()

        self.assertEqual(mock_persist_cognism_data.call_count, 2)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_accounts_to_enrich_by_country")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")
    @patch.object(CognismApiHook, "search_contacts")
    def test_no_data_to_enrich_cognism_salesforce_accounts_by_country(
        self,
        api_hook_mock,
        send_data_to_s3_mock,
        create_schema_mock,
        snowflake_query_mock
    ):
        """
        Test if the enrich_cognism_salesforce_accounts_by_country is working properly
        for when no values are returned by the accounts to enrich query.
        """

        snowflake_query_mock.return_value = None

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_accounts_by_country()

        self.assertEqual(create_schema_mock.call_count, 0)
        self.assertEqual(send_data_to_s3_mock.call_count, 0)
        self.assertEqual(api_hook_mock.call_count, 0)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_accounts_to_enrich_by_country")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")
    @patch.object(CognismApiHook, "post")
    def test_search_calls_on_enrich_cognism_salesforce_accounts_by_country(
        self,
        api_mock,
        send_data_to_s3_mock,
        create_schema_mock,
        snowflake_query_mock
    ):
        """
        Test if the enrich_cognism_salesforce_accounts_by_country is working properly
        for successfully returned accounts to enrich.
        """

        mock_enrich_account_post_values = self.get_account_enrich_success_match_api_result()
        mock_accounts_to_enrich_values = self.get_accounts_to_search_by_country()

        snowflake_query_mock.return_value = [mock_accounts_to_enrich_values]
        api_mock.return_value = mock_enrich_account_post_values

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_accounts_by_country()

        self.assertEqual(api_mock.call_count, 2)
        self.assertEqual(create_schema_mock.call_count, 1)
        self.assertEqual(send_data_to_s3_mock.call_count, 2)
        self.assertEqual(result, True)

    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__get_cognism_salesforce_accounts_to_enrich_by_country")  # noqa: E501
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__create_schema_if_not_exists")
    @patch.object(SalesforceSnowflakeEnrichmentHook, "_SalesforceSnowflakeEnrichmentHook__send_data_to_s3")
    @patch.object(CognismApiHook, "post")
    def test_search_calls_on_enrich_cognism_salesforce_accounts_by_country_multiple_interactions(
        self,
        api_mock,
        send_data_to_s3_mock,
        create_schema_mock,
        snowflake_query_mock
    ):
        """
        Test if the enrich_cognism_salesforce_accounts_by_country is working properly
        for successfully returned accounts to enrich and multiple interactions with the API.
        """

        mock_enrich_account_post_values = self.get_account_enrich_success_match_api_result()
        mock_accounts_to_enrich_values = self.get_accounts_to_search_by_country()

        snowflake_query_mock.return_value = [mock_accounts_to_enrich_values, mock_accounts_to_enrich_values, mock_accounts_to_enrich_values]  # noqa: E501
        api_mock.return_value = mock_enrich_account_post_values

        result = self.salesforce_enrichment_hook.enrich_cognism_salesforce_accounts_by_country()

        self.assertEqual(create_schema_mock.call_count, 1)
        self.assertEqual(api_mock.call_count, 6)
        self.assertEqual(send_data_to_s3_mock.call_count, 6)
        self.assertEqual(result, True)


if __name__ == "__main__":
    unittest.main()
