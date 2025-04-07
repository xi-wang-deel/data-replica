# API Ingestion via Custom Hooks

We use **custom Airflow hooks** to interact with APIs and retrieve data in a standardized, secure, and observable way. This approach ensures consistency across ingestions and provides rich logs and metadata, making auditing and debugging straightforward.

---

## 🧱 Base Architecture

Our approach is built on the `BaseApiHook` class, which inherits from Airflow’s `BaseHook`. It provides core functionality for making resilient, configurable API calls.

### Key Features

- **API Request Handling**  
  Supports common HTTP methods (`GET`, `POST`, `PUT`, `DELETE`, `PATCH`) with built-in error handling and retry mechanisms.

- **Retry Mechanism**  
  Automatically retries failed requests using exponential backoff with optional wait times.

- **Response Parsing**  
  Handles JSON and plain text responses, with optional nested key-path extraction. This enables accurate tracking of rows ingested per API call.

- **Logging**  
  Logs detailed request metadata (duration, status codes, error messages), enhancing observability and debugging.

- **Session Management**  
  Utilizes a persistent `requests.Session` to maintain shared settings across multiple requests efficiently.

- **Convenience Methods**  
  Provides helper methods such as `.get()`, `.post()`, `.put()`, `.delete()` for easier API interactions.

- **Customizability**  
  Accepts custom headers, authentication credentials, and flexible request parameters.

- **Other Handy Options**  
  - `actual_data_keypath`: Partially unnest response payloads if needed.  
  - `skip_if_error`: Continue execution even if a request fails (useful when failures are expected).  
  - `is_full_url`: If the full URL comes from previous responses and can't be split into host and endpoint parts.

---

## 🧩 Building Custom Hooks

We extend `BaseApiHook` to create **provider-specific hooks**. These encapsulate:

- The API host
- Authentication logic
- Common headers
- Shared parameters for that provider

### Naming Convention

We name these classes after the data provider. For example, for Zendesk, we define a `ZendeskHook`.

> 📎 **See example**: [ZendeskHook definition](zendesk.py)

---

## 🚀 Usage in Operators

To use a custom hook within an Airflow operator:

1. Instantiate the hook in the operator’s `execute` method:
   ```python
   self.hook = ZendeskHook(**context)

ps: it is important to pass the DAG context to extract DAG metadata associated with this API call

2. Call the methods to make API requests
   ```python
   data = self.hook.get(endpoint=endpoint)

You can then proceed and process the data.

> 📎 **See example**: [ZendeskHook usage](../operators/zendesk_utils.py)