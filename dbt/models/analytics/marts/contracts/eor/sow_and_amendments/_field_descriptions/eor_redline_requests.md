# eor_redline_requests

{% docs eor_redline_requests__unique_key %}
Unique Key consisting of Redline Request ID, EOR Contract ID, and Redline Request Item ID
{% enddocs %}

{% docs eor_redline_requests__redline_request_status_on_admin_platform %}
Name of current statuse as seen on the Admin Platform
{% enddocs %}

{% docs eor_redline_requests__redline_request_consolidated_type %}
Consolidated redline request type at redline_request_id level. 
'common' if redline_request_type is only 'ADD_NON_SOLICITATION_CLAUSE' or 'ADD_NON_COMPETE_CLAUSE'
'custom' if redline_request_type is only 'OTHER'
'mixed' if redline_request_type satisfies both
{% enddocs %}
