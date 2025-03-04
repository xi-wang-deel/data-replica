# stg_deel_public__work_statements

{% docs stg_deel_public__work_statements__id %}
Primary key - unique id of the work statement
{% enddocs %}

{% docs stg_deel_public__work_statements__contractid %}
ID of the contract
{% enddocs %}

{% docs stg_deel_public__work_statements__clientid %}
Id of the client
{% enddocs %}

{% docs stg_deel_public__work_statements__delegateeid %}
Who delegated signature, reference to Profile table
{% enddocs %}

{% docs stg_deel_public__work_statements__jobtitleid %}
ID of the job title
{% enddocs %}

{% docs stg_deel_public__work_statements__seniorityid %}
Id of the seniority
{% enddocs %}

{% docs stg_deel_public__work_statements__jobtitlename %}
Job title
{% enddocs %}

{% docs stg_deel_public__work_statements__status %}
Status of this work statement
{% enddocs %}

{% docs stg_deel_public__work_statements__rate %}
Rate per scale in cuntract`s currency
{% enddocs %}

{% docs stg_deel_public__work_statements__scale %}
Type of scale for each report
{% enddocs %}

{% docs stg_deel_public__work_statements__scope %}
Scope of work under this statement
{% enddocs %}

{% docs stg_deel_public__work_statements__cyclescale %}
Scale for payment (how often contractor has to be paid)
{% enddocs %}

{% docs stg_deel_public__work_statements__firstcycleday %}
Day of week(1-7)|month(1-31) for payment depends on cycle scale, used in payment cycles dates calculation
{% enddocs %}

{% docs stg_deel_public__work_statements__secondcycleday %}
Day of month(1-31) for second payment in "semimonthly" cycle scale used in cycles dates calculatio
{% enddocs %}

{% docs stg_deel_public__work_statements__cycleend %}
Cycle end can be either 1-31 or 1-7
{% enddocs %}

{% docs stg_deel_public__work_statements__cycleendtype %}
Cycle end can be either 1-31 or 1-7
{% enddocs %}

{% docs stg_deel_public__work_statements__firstpaydate %}
Timestamp of first payment date, picked by client on creation
{% enddocs %}

{% docs stg_deel_public__work_statements__custompaymentduedays %}
Custom amount of days before payment will be available
{% enddocs %}

{% docs stg_deel_public__work_statements__paymentduetype %}
Type of payment due to calculate end value
{% enddocs %}

{% docs stg_deel_public__work_statements__paymentduedays %}
Amount of days(0-90) after cycleEndDay to release money for contractor
{% enddocs %}

{% docs stg_deel_public__work_statements__paybeforeweekends %}
Explains should we release money before weekends or not
{% enddocs %}

{% docs stg_deel_public__work_statements__firstpayment %}
First payment amount
{% enddocs %}

{% docs stg_deel_public__work_statements__clientsignature %}
Signature of the client
{% enddocs %}

{% docs stg_deel_public__work_statements__clientsignedat %}
When did client signed the contract
{% enddocs %}

{% docs stg_deel_public__work_statements__contractor_signature %}
Contractor signature, max long for images
{% enddocs %}

{% docs stg_deel_public__work_statements__contractorsignedat %}
When did contractor signed the contract
{% enddocs %}

{% docs stg_deel_public__work_statements__signed_at %}
When contractor and client signed
{% enddocs %}

{% docs stg_deel_public__work_statements__effectivedate %}
When should this statement start
{% enddocs %}

{% docs stg_deel_public__work_statements__completiondate %}
When will this contract end
{% enddocs %}

{% docs stg_deel_public__work_statements__currency %}
Currency to use for this contract
{% enddocs %}

{% docs stg_deel_public__work_statements__attachment %}
If not empty - name of uploaded file
{% enddocs %}

{% docs stg_deel_public__work_statements__specialclause %}
Special clause for the contract
{% enddocs %}

{% docs stg_deel_public__work_statements__customname %}
When using a custom scale, this will represent the task name (such as "blog post")
{% enddocs %}

{% docs stg_deel_public__work_statements__terminationnoticedays %}
Amount of days for notice before termination
{% enddocs %}

{% docs stg_deel_public__work_statements__onlyclientreports %}
If true, contractor cannot report hours on his own
{% enddocs %}

{% docs stg_deel_public__work_statements__signedat %}
When did work statement was signed
{% enddocs %}

{% docs stg_deel_public__work_statements__amended_fields %}
List of changed fields to track for analytics
{% enddocs %}

{% docs stg_deel_public__work_statements__effective_plain_date %}
When should this statement start
{% enddocs %}

{% docs stg_deel_public__work_statements__first_pay_plain_date %}
Plain date of first pay
{% enddocs %}

{% docs stg_deel_public__work_statements__completion_plain_date %}
Plain date of contract completion
{% enddocs %}

{% docs stg_deel_public__work_statements__last_edited_by_profile_id %}
Id of last editor
{% enddocs %}

{% docs stg_deel_public__work_statements__last_edited_at %}
Timestamp of last edit
{% enddocs %}

{% docs stg_deel_public__work_statements__attachment_filename %}
Readable name of attachment file
{% enddocs %}

{% docs stg_deel_public__work_statements__attachment_updated_at %}
Timestamp of last change of attachment
{% enddocs %}

{% docs stg_deel_public__work_statements__sign_status %}
Status based on sign flow
{% enddocs %}

{% docs stg_deel_public__work_statements__contractor_sign_status %}
Contractor status based on sign flow
{% enddocs %}

{% docs stg_deel_public__work_statements__contractor_sign_status_changed_at %}
Last changes in sign flow by contractor
{% enddocs %}

{% docs stg_deel_public__work_statements__contractor_sign_notes %}
Notes related to sign for contractor
{% enddocs %}

{% docs stg_deel_public__work_statements__client_sign_status %}
Client status based on sign flow
{% enddocs %}

{% docs stg_deel_public__work_statements__client_sign_status_changed_at %}
Last changes in sign flow by client
{% enddocs %}

{% docs stg_deel_public__work_statements__client_sign_notes %}
Notes related to sign for client
{% enddocs %}

{% docs stg_deel_public__work_statements__client_sign_status_changed_by_profile_id %}
Last changes in sign flow by client
{% enddocs %}

{% docs stg_deel_public__work_statements__contractor_sign_status_changed_by_profile_id %}
Last changes in sign flow by contractor
{% enddocs %}

{% docs stg_deel_public__work_statements__expected_delete_as_declined_at %}
Timestamp when move item to deleted if it was declined
{% enddocs %}

{% docs stg_deel_public__work_statements__reminded_to_approve_at %}
Timestamp when email of approve was sent
{% enddocs %}

{% docs stg_deel_public__work_statements__to_be_applied_date %}
Date when should this statement be applied
{% enddocs %}

{% docs stg_deel_public__work_statements__to_be_applied_at %}
Specific date and time when this statement should be moved to active, for work statements with effective date in the future
{% enddocs %}

{% docs stg_deel_public__work_statements__closest_affected_pay_date %}
Date of next closest payment to show what specific payment will be amended even if we don''t have timeline-related changes
{% enddocs %}

{% docs stg_deel_public__work_statements__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__work_statements__createdat %}
ID of the public
{% enddocs %}

{% docs stg_deel_public__work_statements__updatedat %}
ID of the public
{% enddocs %}

{% docs stg_deel_public__work_statements__work_statement_payment_policy_id %}
Foreign key to work_statement_payment_policies
{% enddocs %}