from airflow.exceptions import AirflowException
from deel_custom_packages.operators.stripe import StripeReportsOperator
from unittest.mock import patch, MagicMock
import unittest

report = {"id": "frr_udwhsfdhfd"}
error = {"error": {"message": "API error"}}


class TestStripeReportsOperator(unittest.TestCase):

    def setUp(self):
        """
        Initiates an instance of operator to be tested
        """
        self.report_name = "balance_change_from_activity.itemized.3"
        self.start_date = "2023-01-01"
        self.end_date = "2023-01-31"

        self.operator = StripeReportsOperator(
            task_id="test_stripe_reports_operator",
            report_name=self.report_name,
            start_date=self.start_date,
            end_date=self.end_date,
            columns=None,
        )
        self.operator.hook = MagicMock()

    def test_operator_initialization(self):
        """
        Test that the operator is initialized with the correct parameters
        """
        self.assertEqual(self.operator.report_name, self.report_name)
        self.assertEqual(self.operator.start_date, self.start_date)
        self.assertEqual(self.operator.end_date, self.end_date)

    def test_str_to_unix(self):
        """
        Test that the _str_to_unix method converts a string date to unix timestamp
        """
        unix_timestamp = self.operator._str_to_unix("2023-01-01")
        self.assertEqual(unix_timestamp, 1672531200)

    @patch("deel_custom_packages.operators.stripe.StripeHook")
    def test_create_report_success(self, mock_stripe_hook):
        """
        Test that the _create_report method creates a report successfully and returns the report id
        """
        mock_hook_instance = mock_stripe_hook.return_value
        mock_hook_instance.post.return_value = report["id"]
        self.operator.hook = mock_hook_instance

        report_id = self.operator._create_report()
        self.assertEqual(report_id, report["id"])
        mock_hook_instance.post.assert_called_once()

    @patch("deel_custom_packages.operators.stripe.StripeHook")
    def test_create_report_failure(self, mock_stripe_hook):
        """
        Test that the _create_report method raises an AirflowException if the API request fails
        """
        mock_hook_instance = mock_stripe_hook.return_value
        mock_hook_instance.post.side_effect = AirflowException("API error")
        self.operator.hook = mock_hook_instance

        with self.assertRaises(AirflowException):
            self.operator._create_report()

    @patch("deel_custom_packages.operators.stripe.StripeHook")
    @patch("time.sleep", return_value=None)
    def test_get_report_status(self, mock_sleep, mock_stripe_hook):
        """
        Test that the _get_report_status method gets the report status and returns the report url.
        Also test that it waits if the report is still pending
        """
        success_result = {
            "status": "succeeded",
            "result": {"url": "https://report-url.com", "links": {"has_more": False}}
        }
        pending_result = {"status": "pending"}
        mock_hook_instance = mock_stripe_hook.return_value
        mock_hook_instance.get.side_effect = [pending_result, pending_result, success_result]
        self.operator.hook = mock_hook_instance

        result = self.operator._get_report_status("frr_udwhsfdhfd")

        self.assertEqual(mock_sleep.call_count, 2)  # Ensure it waited once
        self.assertEqual(result, "https://report-url.com")

    @patch("deel_custom_packages.operators.stripe.write_generator_object")
    @patch("deel_custom_packages.operators.stripe.S3Interface")
    @patch("deel_custom_packages.operators.stripe.prep_copy_file")
    def test_get_report_data(self, mock_prep_copy_file, mock_s3, mock_write_generator):
        """
        Test that _get_report_data processes and pushes data to XCom
        """
        mock_write_generator.return_value = {"rows": 10, "file_path": "/tmp/test.csv", "headers": ["col1", "col2"]}
        mock_s3_instance = mock_s3.return_value  # noqa
        mock_prep_copy_file.return_value = "COPY INTO test_table FROM @s3_bucket"
        context = {"ti": MagicMock()}

        self.operator._get_report_data("http://mock_url.com", context)

        context["ti"].xcom_push.assert_any_call(key="sql_copy", value="COPY INTO test_table FROM @s3_bucket")
        context["ti"].xcom_push.assert_any_call(key="csv_headers", value=["col1", "col2"])

    @patch("deel_custom_packages.operators.stripe.StripeHook")
    def test_get_report_data_error_handling(self, mock_stripe_hook):
        """
        Test that _get_report_data raises an AirflowException if the API request fails
        """
        mock_hook_instance = mock_stripe_hook.return_value
        mock_hook_instance.get.side_effect = AirflowException("API error")
        self.operator.hook = mock_hook_instance

        with self.assertRaises(AirflowException):
            self.operator._get_report_data("http://mock_url.com")


if __name__ == "__main__":
    unittest.main()
