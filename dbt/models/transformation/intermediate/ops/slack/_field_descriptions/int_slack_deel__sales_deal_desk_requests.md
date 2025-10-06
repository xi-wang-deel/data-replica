# int_slack_deel__sales_deal_desk_requests

{% docs int_slack_deel__sales_deal_desk_requests__request_type %}
Request Type Value
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__request_type_category %}
Request Type Category
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__request_region %}
Description of the `request_region` field. Provide details about what this field represents, any transformations applied, or business logic involved.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__request_segment %}
Description of the `request_segment` field. Define the segments and explain any specific categorizations.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__salesforce_opportunity_id %}
Description of the `salesforce_opportunity_id` field. Explains how the ID is extracted and used, particularly for tracking purposes in Salesforce.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__salesforce_opportunity_link %}
Description of the `salesforce_opportunity_link` field, providing a direct URL to the Salesforce opportunity.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__dealhub_quote_link %}
Description of the `dealhub_quote_link` field, providing a direct URL to the quote opportunity.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__organization_id %}
Description of the `organization_id` field, extracted from the Admin Link URL. Explains how it links to the organization in Deel's system.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__organization_admin_link %}
Details about the `organization_admin_link` field, providing an admin link for organization management.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__was_sop_reviewed %}
Details about whether the SOP was reviewed (`was_sop_reviewed` field). This is a boolean indicator of SOP review status.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__request_description %}
Description of the `request_description` field, containing a summary of the request details.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__username %}
Explanation of the `username` field, identifying the primary requester or associated user for the request.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__problem_statement %}
Problem statement field from the Deel Desk Falcon app. This field helps identify and categorize request types that were 'Not included in the list', enabling better classification and potential addition of new categories. When populated, provides context about the specific issue or challenge the requester is facing.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__expected_outcome %}
Expected outcome field from the Deel Desk Falcon app. This field helps identify and categorize request types that were 'Not included in the list', enabling better classification and potential addition of new categories. When populated, describes what the requester expects to achieve as a result of their request.
{% enddocs %}

{% docs int_slack_deel__sales_deal_desk_requests__is_duplicate_request %}
Boolean flag indicating if the request is marked as a duplicate. Duplicate requests are identified by the presence of a :x: emoji reaction on the Slack message. This field helps exclude duplicate requests from reporting when reps submit multiple requests due to automation delays.
{% enddocs %}
