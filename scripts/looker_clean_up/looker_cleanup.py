import looker_sdk
import os
import csv
import datetime
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# Access the environment variables in local env file
base_url = os.getenv("LOOKERSDK_BASE_URL")
api_version = os.getenv("LOOKERSDK_API_VERSION")
verify_ssl = os.getenv("LOOKERSDK_VERIFY_SSL")
timeout = os.getenv("LOOKERSDK_TIMEOUT")
client_id = os.getenv("LOOKERSDK_CLIENT_ID")
client_secret = os.getenv("LOOKERSDK_CLIENT_SECRET")

print("All environment variables set.")

# Create SDK object
sdk = looker_sdk.init40()


def read_csv_column_to_list(file_path, column_name):

    # Open the CSV file
    with open(file_path, mode='r', newline='', encoding='utf-8') as csvfile:
        # Create a CSV reader object
        csv_reader = csv.DictReader(csvfile)

        column_data = [row[column_name] for row in csv_reader]

    return column_data


class LookerCleanup:
    def __init__(self, results_url, id_col_name, id_url):
        self.results_url = results_url
        self.id_col_name = id_col_name
        self.id_url = id_url

    def cleanup(self):
        ids = read_csv_column_to_list(self.id_url, self.id_col_name)

        with open(self.results_url, 'w', newline='') as csv_file:
            writer = csv.writer(csv_file)
            writer.writerow(['timestamp', 'id', 'result'])

            for item_id in ids:
                try:
                    self.delete_item(item_id)
                    print(f"Item with ID {item_id} has been soft deleted.")
                    writer.writerow([datetime.datetime.now(), item_id, 'success'])
                except Exception as e:
                    print(f"Error deleting item with ID {item_id}: {str(e)}")
                    writer.writerow([datetime.datetime.now(), item_id, 'fail'])

    def delete_item(self, item_id):
        raise NotImplementedError("Subclasses must implement the delete_item method.")


class DashboardCleanup(LookerCleanup):
    def delete_item(self, dashboard_id):
        dashboard = sdk.dashboard(dashboard_id)
        print(dashboard.title)

        sdk.update_dashboard(
            dashboard_id,
            body=looker_sdk.models.WriteDashboard(deleted=True)
        )


class LookCleanup(LookerCleanup):
    def delete_item(self, look_id):
        look = sdk.look(look_id)
        print(look.title)

        sdk.update_look(
            look_id,
            body=looker_sdk.models.WriteLookWithQuery(deleted=True)
        )


if __name__ == "__main__":
    # dashboard_cleanup = DashboardCleanup(
    #     results_url='/path/to/dashboard_results.csv',
    #     id_col_name='ID',
    #     id_url='/path/to/dashboard_ids.csv'
    # )
    # dashboard_cleanup.cleanup()
    #
    # look_cleanup = LookCleanup(
    #     results_url='/path/to/look_results.csv',
    #     id_col_name='ID',
    #     id_url='/path/to/look_ids.csv'
    # )
    # look_cleanup.cleanup()
    print("Uncomment one option to run")
