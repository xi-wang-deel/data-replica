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

        with patch("deel_custom_packages.operators.stripe.Secrets.get_secret") as mock_get_secret:
            mock_get_secret.return_value = "sk_test_1234567890"
            self.operator = StripeReportsOperator(
                task_id="test_stripe_reports_operator",
                report_name=self.report_name,
                start_date=self.start_date,
                end_date=self.end_date,
                columns=None,
            )

    def test_operator_initialization(self):
        """
        Test that the operator is initialized with the correct parameters
        """
        self.assertEqual(self.operator.report_name, self.report_name)
        self.assertEqual(self.operator.start_date, self.start_date)
        self.assertEqual(self.operator.end_date, self.end_date)
        self.assertEqual(self.operator.headers["Content-Type"], "application/x-www-form-urlencoded")

    def test_str_to_unix(self):
        """
        Test that the _str_to_unix method converts a string date to unix timestamp
        """
        unix_timestamp = self.operator._str_to_unix("2023-01-01")
        self.assertEqual(unix_timestamp, 1672531200)

    @patch("deel_custom_packages.operators.stripe.make_request")
    def test_create_report_success(self, mock_request):
        """
        Test that the _create_report method creates a report successfully and returns the report id
        """
        mock_response = MagicMock()
        mock_response.json.return_value = report
        mock_request.return_value = mock_response

        report_id = self.operator._create_report()
        self.assertEqual(report_id, report["id"])
        mock_request.assert_called_once()

    @patch("deel_custom_packages.operators.stripe.make_request")
    def test_create_report_failure(self, mock_request):
        """
        Test that the _create_report method raises an AirflowException if the API request fails
        """
        mock_response = MagicMock()
        mock_response.json.return_value = error
        mock_request.return_value = mock_response
        mock_request.side_effect = Exception("API error")

        with self.assertRaises(AirflowException):
            self.operator._create_report()

    @patch("deel_custom_packages.operators.stripe.make_request")
    @patch("time.sleep", return_value=None)
    def test_get_report_status(self, mock_sleep, mock_request):
        """
        Test that the _get_report_status method gets the report status and returns the report url.
        Also test that it waits if the report is still pending
        """
        pending_response = MagicMock()
        pending_response.json.return_value = {"status": "pending"}

        success_response = MagicMock()
        success_response.json.return_value = {
            "status": "succeeded",
            "result": {"url": "https://report-url.com", "links": {"has_more": False}}
        }
        mock_request.side_effect = [pending_response, pending_response, success_response]
        result = self.operator._get_report_status("frr_udwhsfdhfd")

        self.assertEqual(mock_sleep.call_count, 2)
        self.assertEqual(result, "https://report-url.com")

    @patch("deel_custom_packages.operators.stripe.make_request")
    @patch("deel_custom_packages.operators.stripe.write_csv_object")
    @patch("deel_custom_packages.operators.stripe.S3Interface")
    @patch("deel_custom_packages.operators.stripe.prep_copy_file")
    def test_get_report_data(self, mock_prep_copy_file, mock_s3, mock_write_csv_object, mock_make_request):
        """
        This tests the _get_report_data method gets data from the API and returns the csv headers and sql copy in xcoms
        All other services required are mocked.
        """
        # Mock the report data response (CSV format)
        mock_csv_content = "col1,col2\nval1,val2\nval3,val4"
        mock_response = MagicMock()
        mock_response.text = mock_csv_content
        mock_make_request.return_value = mock_response

        # Mock the write_csv_object to return a fake file name
        mock_write_csv_object.return_value = "/tmp/fake_delta.csv"

        # Mock the prep_copy_file to return a fake SQL copy command
        mock_prep_copy_file.return_value = "COPY INTO table FROM stage"

        # Create a mock for the Airflow task instance (for xcom_push)
        mock_ti = MagicMock()
        mock_context = {"ti": mock_ti}

        self.operator._get_report_data("https://fake-report-url.com", context=mock_context)

        # Assertions for mocked services using the assert_called_once_with method
        mock_make_request.assert_called_once_with(url="https://fake-report-url.com", headers=self.operator.headers)

        mock_write_csv_object.assert_called_once_with(
            filename=f"{self.operator.table_name}_delta.csv",
            csv_data=mock_csv_content
        )

        mock_prep_copy_file.assert_called_once_with(
            mock_s3.return_value, ["/tmp/fake_delta.csv"], self.operator.table_name, do_truncate=False
        )

        # Assertions for xcom_push
        mock_ti.xcom_push.assert_any_call(key="sql_copy", value="COPY INTO table FROM stage")
        mock_ti.xcom_push.assert_any_call(key="csv_headers", value=["col1", "col2"])

    @patch("deel_custom_packages.operators.stripe.make_request")
    def test_get_report_data_error_handling(self, mock_make_request):
        mock_response = MagicMock()
        mock_response.raise_for_status.side_effect = Exception("API request failed")
        mock_make_request.return_value = mock_response

        with self.assertRaises(AirflowException):
            self.operator._get_report_data("https://mock-url.com/report")


if __name__ == "__main__":
    unittest.main()
