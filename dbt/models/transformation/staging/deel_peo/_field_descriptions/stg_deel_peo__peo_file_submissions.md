# stg_deel_peo__peo_file_submissions
{% docs deel_peo_file_submissions__peo_file_submission_id %}
Table row identification value
{% enddocs %}

{% docs deel_peo_file_submissions__peo_file_submission_public_id %}
record public unique id
{% enddocs %}

{% docs deel_peo_file_submissions__peo_file_id %}
foreign key for the files
{% enddocs %}

{% docs deel_peo_file_submissions__deel_owner_profile_id %}
foreign key for the profile
{% enddocs %}

{% docs deel_peo_file_submissions__deel_reviewer_profile_id %}
foreign key for the profile of the user who has reviewed the files
{% enddocs %}

{% docs deel_peo_file_submissions__contract_requirement_id %}
foreign key if the submission is related to a contract requirement
{% enddocs %}

{% docs deel_peo_file_submissions__deel_contract_id %}
foreign key if the submission is related to a contract
{% enddocs %}

{% docs deel_peo_file_submissions__reviewer %}
User type who has to review the submission
{% enddocs %}

{% docs deel_peo_file_submissions__update_notes %}
Additional info for any update
{% enddocs %}

{% docs deel_peo_file_submissions__rejection_reason %}
reason for rejecting the file uploaded
{% enddocs %}

{% docs deel_peo_file_submissions__status %}
status of the submission
{% enddocs %}

{% docs deel_peo_file_submissions__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_file_submissions__updated_at %}
Date of the record last update
{% enddocs %}

{% docs deel_peo_file_submissions__rejected_at %}
rejection date of this document
{% enddocs %}

{% docs deel_peo_file_submissions__approved_at %}
approval date of this document
{% enddocs %}

{% docs deel_peo_file_submissions__archived_at %}
when the submission was archived
{% enddocs %}