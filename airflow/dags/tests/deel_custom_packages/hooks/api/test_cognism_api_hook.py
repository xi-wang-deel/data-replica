import unittest

from unittest.mock import patch

from datetime import datetime, timezone

from deel_custom_packages.hooks.api.cognism_api_hook import CognismApiHook


class TestCognismApiHook(unittest.TestCase):
    """
    Deel CognismAPIHook Unit Tests Class.
    """

    def setUp(self):
        """
        This function configures the CognismAPIHook test suite.
        """

        self.api_token = "cognism-api-access-token"
        self.base_url = "https://cognism.api.unit.testing"

        self.cognism_api_hook = CognismApiHook(
            base_url=self.base_url,
            api_token=self.api_token
        )

    def get_contact_enrich_success_match_api_result(self):
        """
        Return a mock result for /api/search/contact/enrich
        endpoint.
        """

        return {
            "matchScore": 100,
            "results": [
                {
                    "firstName": "John",
                    "lastName": "Doe",
                    "hasSeniority": False,
                    "hasJobFunction": False,
                    "hasManagementLevel": False,
                    "hasLastConfirmed": False,
                    "redeemId": "contact-redeem-id"
                }
            ]
        }

    def get_contact_enrich_not_matched_api_result(self):
        """
        Return a mock result for /api/search/contact/enrich
        endpoint for not matched searches.
        """

        return {
            "matchScore": 0,
            "results": []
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

    def get_account_enrich_not_matched_api_result(self):
        """
        Return a mock result for /api/search/account/enrich
        endpoint for not matched searches.
        """

        return {
            "matchScore": 0,
            "results": []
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
                    "employees": 20
                }
            ]
        }

    def get_contact_search_api_success_api_result(self):
        """
        Return a mock result for /api/search/contact/search
        endpoint.
        """

        return {
            "lastReturnedKey": "",
            "totalResults": 2,
            "results": [
                {
                    "id": "some-result-id",
                    "firstName": "John",
                    "jobTitle": "Data Engineer",
                    "account": {
                        "name": "Engineering",
                        "id": "some-account-id"
                    }
                },
                {
                    "id": "some-result-id-2",
                    "firstName": "Jane",
                    "jobTitle": "Data Scientist",
                    "account": {
                        "name": "Science",
                        "id": "some-account-id"
                    }
                },
            ]
        }

    @patch("deel_custom_packages.hooks.api.cognism_api_hook.datetime")
    def test_success_format_results_decorator(self, mock_datetime):
        """
        Test if the format results decorator is workign properly
        for successfull API calls.
        """

        mock_unique_id = "mock-some-unique-id"
        mock_enrichment_type = "MOCK_ENRICHMENT"
        mock_datetime_value = datetime(2025, 5, 2, 10, 30, tzinfo=timezone.utc)

        mock_datetime.now.return_value = mock_datetime_value

        mock_api_response = {
            "matchScore": 100,
            "results": [
                {
                    "firstName": "John",
                    "lastName": "Doe",
                    "hasSeniority": False,
                    "hasJobFunction": False,
                    "hasManagementLevel": False,
                    "hasLastConfirmed": False,
                    "redeemId": "contact-redeem-id"
                }
            ]
        }

        expected_output = [
            {
                "unique_key": mock_unique_id,
                "enrichment_platform": "AIRFLOW",
                "enrichment_engine": "COGNISM_API",
                "response_status": "SUCCESS",
                "enrichment_type": mock_enrichment_type,
                "enriched_at": mock_datetime_value.strftime("%Y-%m-%d %H:%M:%S.%f"),
                "matchScore": 100,
                "firstName": "John",
                "lastName": "Doe",
                "hasSeniority": False,
                "hasJobFunction": False,
                "hasManagementLevel": False,
                "hasLastConfirmed": False,
                "redeemId": "contact-redeem-id"
            }
        ]

        @CognismApiHook.format_enrichment_api_response
        def mock_api_call(unique_id: str, enrichment_type: str):
            return mock_api_response

        formatted_result = mock_api_call(
            unique_id=mock_unique_id,
            enrichment_type=mock_enrichment_type
        )

        self.assertListEqual(expected_output, formatted_result)

    @patch("deel_custom_packages.hooks.api.cognism_api_hook.datetime")
    def test_error_format_results_decorator(self, mock_datetime):
        """
        Test if the format results decorator is workign properly
        for error API calls.
        """

        mock_unique_id = "mock-some-unique-id"
        mock_enrichment_type = "MOCK_ENRICHMENT"
        mock_error_message = "Forced error for testing class behavior"
        mock_datetime_value = datetime(2025, 5, 2, 10, 30, tzinfo=timezone.utc)

        mock_datetime.now.return_value = mock_datetime_value

        expected_output = [
            {
                "unique_key": mock_unique_id,
                "input_parameters": {},
                "error_message": mock_error_message,
                "enrichment_platform": "AIRFLOW",
                "enrichment_engine": "COGNISM_API",
                "enriched_at": mock_datetime_value.strftime("%Y-%m-%d %H:%M:%S.%f"),
                "enrichment_type": mock_enrichment_type,
                "response_status": "ERROR"
            }
        ]

        @CognismApiHook.format_enrichment_api_response
        def mock_api_call(unique_id: str, enrichment_type: str):
            raise RuntimeError(
                mock_error_message
            )

        formatted_result = mock_api_call(
            unique_id=mock_unique_id,
            enrichment_type=mock_enrichment_type
        )

        self.assertListEqual(expected_output, formatted_result)

    def test_authorization_headers_structure(self):
        """
        Test if the Authorization headers contains the expected attributes.
        """

        get_authorization_headers_function = getattr(
            self.cognism_api_hook, "_CognismApiHook__get_authorization_headers"
        )

        expected_authorization_header = {
            "Authorization": f"Bearer {self.api_token}",
            "Content-Type": "application/json"
        }

        authorization_headers = get_authorization_headers_function(
            api_token=self.api_token
        )

        self.assertEqual(authorization_headers, expected_authorization_header)

    @patch.object(CognismApiHook, 'post')
    def test_success_redeem_contacts(self, mock_post):
        """
        Test if the redeem contacts is working properly for successful API
        calls.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine',
            'enriched_at', 'response_status', 'enrichment_type', 'totalResults',
            'firstName', 'lastName', 'jobTitle', 'redeemId', 'account'
        ]

        mock_contact_redeem_ids = [
            "some-redeem-id-1",
            "some-redeem-id-2",
            "some-redeem-id-3",
            "some-redeem-id-4",
        ]

        mock_api_return = self.get_contact_redeem_api_success_api_result()

        mock_post.return_value = mock_api_return

        df_redeem_results, df_redeem_failures = self.cognism_api_hook.redeem_contacts(
            cognism_ids=mock_contact_redeem_ids,
            fetch_size=2  # Split the input dataframe to make 2 calls
        )

        self.assertEqual(mock_post.call_count, 2)
        self.assertEqual(df_redeem_results.shape[0], 4)
        self.assertEqual(df_redeem_failures.shape[0], 0)
        self.assertListEqual(expected_result_columns, df_redeem_results.columns.tolist())

    @patch.object(CognismApiHook, 'post')
    def test_error_redeem_contacts(self, mock_post):
        """
        Test if the redeem contacts API call is working properly
        with failed requests.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'totalResults', 'firstName',
            'lastName', 'jobTitle', 'redeemId', 'account'
        ]

        expected_failure_columns = [
            'unique_key', 'input_parameters', 'error_message',
            'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'enrichment_type', 'response_status'
        ]

        mock_contact_redeem_ids = [
            "some-redeem-id-1",
            "some-redeem-id-2",
            "some-redeem-id-3",
            "some-redeem-id-4",
        ]

        mock_api_error_message = "Unit Tests Error Message."
        mock_api_return = self.get_contact_redeem_api_success_api_result()

        mock_post.side_effect = [
            mock_api_return,
            RuntimeError(mock_api_error_message)
        ]

        df_redeem_results, df_redeem_failures = self.cognism_api_hook.redeem_contacts(
            cognism_ids=mock_contact_redeem_ids,
            fetch_size=2  # Split the input dataframe to make 2 calls
        )

        self.assertEqual(mock_post.call_count, 2)
        self.assertEqual(df_redeem_results.shape[0], 2)
        self.assertEqual(df_redeem_failures.shape[0], 1)
        self.assertListEqual(expected_result_columns, df_redeem_results.columns.tolist())
        self.assertListEqual(expected_failure_columns, df_redeem_failures.columns.tolist())

    @patch.object(CognismApiHook, 'post')
    def test_success_redeem_accounts(self, mock_post):
        """
        Test if the redeem accounts call is working properly for successful API
        calls.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine',
            'enriched_at', 'response_status', 'enrichment_type',
            'totalResults', 'name', 'id', 'website', 'employees'
        ]

        mock_account_redeem_ids = [
            "some-redeem-id-1",
            "some-redeem-id-2",
            "some-redeem-id-3",
            "some-redeem-id-4",
        ]

        mock_api_return = self.get_account_redeem_api_success_api_result()

        mock_post.return_value = mock_api_return

        df_redeem_results, df_redeem_failures = self.cognism_api_hook.redeem_accounts(
            cognism_ids=mock_account_redeem_ids,
            fetch_size=2  # Split the input dataframe to make 2 calls
        )

        self.assertEqual(mock_post.call_count, 2)
        self.assertEqual(df_redeem_results.shape[0], 4)
        self.assertEqual(df_redeem_failures.shape[0], 0)
        self.assertListEqual(expected_result_columns, df_redeem_results.columns.tolist())

    @patch.object(CognismApiHook, 'post')
    def test_error_redeem_accounts(self, mock_post):
        """
        Test if the redeem accounts API call is working properly
        with failed requests.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'totalResults', 'name', 'id',
            'website', 'employees'
        ]

        expected_failure_columns = [
            'unique_key', 'input_parameters', 'error_message',
            'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'enrichment_type', 'response_status'
        ]

        mock_account_redeem_ids = [
            "some-redeem-id-1",
            "some-redeem-id-2",
            "some-redeem-id-3",
            "some-redeem-id-4",
        ]

        mock_api_error_message = "Unit Tests Error Message."
        mock_api_return = self.get_account_redeem_api_success_api_result()

        mock_post.side_effect = [
            mock_api_return,
            RuntimeError(mock_api_error_message)
        ]

        df_redeem_results, df_redeem_failures = self.cognism_api_hook.redeem_accounts(
            cognism_ids=mock_account_redeem_ids,
            fetch_size=2
        )

        self.assertEqual(mock_post.call_count, 2)
        self.assertEqual(df_redeem_results.shape[0], 2)
        self.assertEqual(df_redeem_failures.shape[0], 1)
        self.assertListEqual(expected_result_columns, df_redeem_results.columns.tolist())
        self.assertListEqual(expected_failure_columns, df_redeem_failures.columns.tolist())

    @patch.object(CognismApiHook, 'post')
    def test_success_enrich_contacts(self, mock_post):
        """
        Test if the contact enrichment API calls are working
        properly for success API calls.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine',
            'enriched_at', 'response_status', 'enrichment_type',
            'matchScore', 'firstName', 'lastName', 'hasSeniority',
            'hasJobFunction', 'hasManagementLevel', 'hasLastConfirmed',
            'redeemId'
        ]

        mock_contacts_to_enrich = [
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/john-doe",
                    "firstName": "John",
                    "lastName": "Doe",
                    "email": "john.doe@foo.com"
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/jane-doe",
                    "firstName": "Jane",
                    "lastName": "Doe",
                    "email": "jane.doe@foo.com"
                }
            }
        ]

        mock_api_return = self.get_contact_enrich_success_match_api_result()

        mock_post.return_value = mock_api_return

        df_enriched_contacts, df_enrichment_failures = self.cognism_api_hook.enrich_contacts(
            objects_to_enrich=mock_contacts_to_enrich
        )

        self.assertEqual(mock_post.call_count, len(mock_contacts_to_enrich))
        self.assertEqual(expected_result_columns, df_enriched_contacts.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 0)
        self.assertEqual(df_enriched_contacts.shape[0], 2)

    @patch.object(CognismApiHook, 'post')
    def test_succes_enrich_not_matched_contacts(self, mock_post):
        """
        Test if the contact enrichment API calls are working
        properly for success not matching API calls.
        """

        mock_contacts_to_enrich = [
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/john-doe",
                    "firstName": "John",
                    "lastName": "Doe",
                    "email": "john.doe@foo.com"
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/jane-doe",
                    "firstName": "Jane",
                    "lastName": "Doe",
                    "email": "jane.doe@foo.com"
                }
            }
        ]

        mock_api_return = self.get_contact_enrich_not_matched_api_result()

        mock_post.return_value = mock_api_return

        df_enriched_contacts, df_enrichment_failures = self.cognism_api_hook.enrich_contacts(
            objects_to_enrich=mock_contacts_to_enrich
        )

        self.assertEqual(mock_post.call_count, len(mock_contacts_to_enrich))
        self.assertEqual(df_enrichment_failures.shape[0], 0)
        self.assertEqual(df_enriched_contacts.shape[0], 0)

    @patch.object(CognismApiHook, 'post')
    def test_error_enrich_contacts(self, mock_post):
        """
        Test if the contact enrichment API calls are working
        properly for error API calls.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine', 'enriched_at', 'response_status',
            'enrichment_type', 'matchScore', 'firstName', 'lastName', 'hasSeniority', 'hasJobFunction',
            'hasManagementLevel', 'hasLastConfirmed', 'redeemId'
        ]

        expected_failure_columns = [
            'unique_key', 'input_parameters', 'error_message', 'enrichment_platform',
            'enrichment_engine', 'enriched_at', 'enrichment_type', 'response_status'
        ]

        mock_api_error_message = "Forced Unit tests error message"

        mock_contacts_to_enrich = [
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/john-doe",
                    "firstName": "John",
                    "lastName": "Doe",
                    "email": "john.doe@foo.com"
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key-error",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/jane-doe",
                    "firstName": "Jane",
                    "lastName": "Doe",
                    "email": "jane.doe@foo.com"
                }
            }
        ]

        mock_api_return = self.get_contact_enrich_success_match_api_result()

        mock_post.side_effect = [
            mock_api_return,
            RuntimeError(mock_api_error_message)
        ]

        df_enriched_contacts, df_enrichment_failures = self.cognism_api_hook.enrich_contacts(
            objects_to_enrich=mock_contacts_to_enrich
        )

        self.assertEqual(mock_post.call_count, len(mock_contacts_to_enrich))
        self.assertEqual(expected_result_columns, df_enriched_contacts.columns.to_list())
        self.assertEqual(expected_failure_columns, df_enrichment_failures.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 1)
        self.assertEqual(df_enriched_contacts.shape[0], 1)

    @patch.object(CognismApiHook, 'post')
    def test_success_enrich_accounts(self, mock_post):
        """
        Test if the accounts enrichment API calls are working
        properly for success API calls.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'matchScore', 'name', 'id', 'hasOfficePhoneNumbers',
            'hasHqPhoneNumbers', 'hasHiringEvent'
        ]

        mock_accounts_to_enrich = [
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/dummy-company-linkedin",
                    "website": "www.dummy.com",
                    "domain": "dummy.com",
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/xyz-company-linkedin",
                    "website": "www.xyz.com",
                    "domain": "xyz.com",
                }
            }
        ]

        mock_api_return = self.get_account_enrich_success_match_api_result()

        mock_post.return_value = mock_api_return

        df_enriched_accounts, df_enrichment_failures = self.cognism_api_hook.enrich_accounts(
            objects_to_enrich=mock_accounts_to_enrich
        )

        self.assertEqual(mock_post.call_count, len(mock_accounts_to_enrich))
        self.assertEqual(expected_result_columns, df_enriched_accounts.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 0)
        self.assertEqual(df_enriched_accounts.shape[0], 2)

    @patch.object(CognismApiHook, 'post')
    def test_succes_enrich_not_matched_accounts(self, mock_post):
        """
        Test if the account enrichment API calls are working
        properly for success not matching API calls.
        """

        mock_accounts_to_enrich = [
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/dummy-company-linkedin",
                    "website": "www.dummy.com",
                    "domain": "dummy.com",
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/xyz-company-linkedin",
                    "website": "www.xyz.com",
                    "domain": "xyz.com",
                }
            }
        ]

        mock_api_return = self.get_account_enrich_not_matched_api_result()

        mock_post.return_value = mock_api_return

        df_enriched_accounts, df_enrichment_failures = self.cognism_api_hook.enrich_accounts(
            objects_to_enrich=mock_accounts_to_enrich
        )

        self.assertEqual(mock_post.call_count, len(mock_accounts_to_enrich))
        self.assertEqual(df_enrichment_failures.shape[0], 0)
        self.assertEqual(df_enriched_accounts.shape[0], 0)

    @patch.object(CognismApiHook, 'post')
    def test_error_enrich_accounts(self, mock_post):
        """
        Test if the contact enrichment API calls are working
        properly for error API calls.
        """

        expected_result_columns = [
            'unique_key', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'matchScore', 'name', 'id', 'hasOfficePhoneNumbers',
            'hasHqPhoneNumbers', 'hasHiringEvent'
        ]

        expected_failure_columns = [
            'unique_key', 'input_parameters', 'error_message', 'enrichment_platform',
            'enrichment_engine', 'enriched_at', 'enrichment_type', 'response_status'
        ]

        mock_api_error_message = "Forced Unit tests error message"

        mock_contacts_to_enrich = [
            {
                "UNIQUE_KEY": "some-unique-key",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/john-doe",
                    "firstName": "John",
                    "lastName": "Doe",
                    "email": "john.doe@foo.com"
                }
            },
            {
                "UNIQUE_KEY": "some-unique-key-error",
                "INPUT_PARAMETERS": {
                    "linkedinUrl": "https://linkedin.com/jane-doe",
                    "firstName": "Jane",
                    "lastName": "Doe",
                    "email": "jane.doe@foo.com"
                }
            }
        ]

        mock_api_return = self.get_account_enrich_success_match_api_result()

        mock_post.side_effect = [
            mock_api_return,
            RuntimeError(mock_api_error_message)
        ]

        df_enriched_contacts, df_enrichment_failures = self.cognism_api_hook.enrich_accounts(
            objects_to_enrich=mock_contacts_to_enrich
        )

        self.assertEqual(mock_post.call_count, len(mock_contacts_to_enrich))
        self.assertEqual(expected_result_columns, df_enriched_contacts.columns.to_list())
        self.assertEqual(expected_failure_columns, df_enrichment_failures.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 1)
        self.assertEqual(df_enriched_contacts.shape[0], 1)

    @patch.object(CognismApiHook, 'post')
    def test_success_search_contacts_with_no_results_render(self, mock_post):
        """
        Test if search contacts API calls are working
        properly for success API calls.
        """

        expected_result_columns = [
            'unique_key', 'search_criteria', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'result_count'
        ]

        mock_search_filters = [
            {
                "UNIQUE_KEY": "some-account-id",
                "SEARCH_FILTERS": {
                    "countries": ["Brazil"],
                    "account": {
                        "ids": ["some-account-id"],
                    }
                }
            }
        ]

        mock_api_return = self.get_contact_search_api_success_api_result()

        mock_post.return_value = mock_api_return

        df_enriched_accounts, df_enrichment_failures = self.cognism_api_hook.search_contacts(
            input_parameters=mock_search_filters,
            fetch_size=1,
            page_cursor="",
            enrichment_type="SEARCH_CONTACTS_BY_COUNTRY",
            max_parallelism=1
        )

        self.assertEqual(mock_post.call_count, len(mock_search_filters))
        self.assertEqual(expected_result_columns, df_enriched_accounts.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 0)
        self.assertEqual(df_enriched_accounts.shape[0], len(mock_search_filters))

    @patch.object(CognismApiHook, 'post')
    def test_error_search_contacts_with_no_results_render(self, mock_post):
        """
        Test if search contacts API calls error handling is working
        as expected.
        """

        mock_api_error_message = "Forced Unit tests error message"

        expected_result_columns = [
            'unique_key', 'search_criteria', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'result_count'
        ]

        expected_failure_columns = [
            'unique_key', 'input_parameters', 'error_message', 'enrichment_platform',
            'enrichment_engine', 'enriched_at', 'enrichment_type', 'response_status'
        ]

        mock_search_filters = [
            {
                "UNIQUE_KEY": "some-account-id",
                "SEARCH_FILTERS": {
                    "countries": ["Brazil"],
                    "account": {
                        "ids": ["some-account-id"],
                    }
                }
            },
            {
                "UNIQUE_KEY": "some-account-id",
                "SEARCH_FILTERS": {
                    "countries": ["United States"],
                    "account": {
                        "ids": ["some-account-id"],
                    }
                }
            }
        ]

        mock_api_return = self.get_contact_search_api_success_api_result()

        mock_post.side_effect = [
            mock_api_return,
            RuntimeError(mock_api_error_message)
        ]

        df_enriched_accounts, df_enrichment_failures = self.cognism_api_hook.search_contacts(
            input_parameters=mock_search_filters,
            fetch_size=1,
            page_cursor="",
            enrichment_type="SEARCH_CONTACTS_BY_COUNTRY",
            max_parallelism=1
        )

        self.assertEqual(mock_post.call_count, len(mock_search_filters))
        self.assertEqual(expected_result_columns, df_enriched_accounts.columns.to_list())
        self.assertEqual(expected_failure_columns, df_enrichment_failures.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 1)
        self.assertEqual(df_enriched_accounts.shape[0], 1)

    @patch.object(CognismApiHook, 'post')
    def test_success_search_contacts_with_results_render(self, mock_post):
        """
        Test if search contacts API calls are working
        properly for success API calls with result rendering.
        """

        expected_result_columns = [
            'unique_key', 'search_criteria', 'enrichment_platform', 'enrichment_engine', 'enriched_at',
            'response_status', 'enrichment_type', 'result_count', "results"
        ]

        mock_search_filters = [
            {
                "UNIQUE_KEY": "some-account-id",
                "SEARCH_FILTERS": {
                    "countries": ["Brazil"],
                    "account": {
                        "ids": ["some-account-id"],
                    }
                }
            }
        ]

        mock_api_return = self.get_contact_search_api_success_api_result()

        mock_post.return_value = mock_api_return

        df_enriched_accounts, df_enrichment_failures = self.cognism_api_hook.search_contacts(
            input_parameters=mock_search_filters,
            fetch_size=1,
            page_cursor="",
            enrichment_type="SEARCH_CONTACTS_BY_COUNTRY",
            max_parallelism=1,
            render_search_results=True
        )

        self.assertEqual(mock_post.call_count, len(mock_search_filters))
        self.assertEqual(expected_result_columns, df_enriched_accounts.columns.to_list())
        self.assertEqual(df_enrichment_failures.shape[0], 0)
        self.assertEqual(df_enriched_accounts.shape[0], len(mock_search_filters))
        self.assertEqual(df_enriched_accounts["results"].iloc[0], mock_api_return["results"])


if __name__ == "__main__":
    unittest.main()
