{% docs deel_mobility_subscriptions__id %}
Mobility subscription id
{% enddocs %}

{% docs deel_mobility_subscriptions__profile_id %}
Profile id related to the Deel profile object
{% enddocs %}

{% docs deel_mobility_subscriptions__contract_id %}
Contract.oid related to the Deel contract object. Note that this is the oid not id.
{% enddocs %}

{% docs deel_mobility_subscriptions__management_fee %}
Management fee object for subscription value in USD
{% enddocs %}

{% docs deel_mobility_subscriptions__management_fee_local_currency %}
Management fee object for subscription value in local currency
{% enddocs %}

{% docs deel_mobility_subscriptions__created_at %}
Timestamp when subscription was created
{% enddocs %}

{% docs deel_mobility_subscriptions__updated_at %}
Timestamp when subscription was updated
{% enddocs %}


{% docs deel_mobility_visa_applications__id %}
Mobility visa application id
{% enddocs %}

{% docs deel_mobility_visa_applications__applicant_id %}
Visa applicant id for whom the application is created for, a foreign key to the visa applicant model
{% enddocs %}

{% docs deel_mobility_visa_applications_company_id %}
Company id that has started the application for an applicant, a foreign key to the companies model
{% enddocs %}

{% docs deel_mobility_visa_applications__status %}
Visa application status
{% enddocs %}


{% docs deel_mobility_visa_applications__created_at %}
Timestamp when visa application was created
{% enddocs %}

{% docs deel_mobility_visa_applications__updated_at %}
Timestamp when visa application was updated
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__id %}
Work authorization verification id
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__applicant_id %}
Visa applicant id for whom the work authorization verification is created for, a foreign key to the visa applicant model
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__agent_id %}
GM agent id assigned to this verification, a foreign key to the agent model
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__company_id %}
Company id that has started the work authorization verification for an applicant, a foreign key to the companies model
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__status %}
Work authorization verification status
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__customer_success_id %}
CSM profile id assigned to this verification, a foreign key to the profiles model
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__employee_experience_id %}
EX profile id assigned to this verification, a foreign key to the profiles model
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__created_at %}
Timestamp when work authorization verification was created
{% enddocs %}

{% docs deel_mobility_work_authorization_verifications__updated_at %}
Timestamp when work authorization verification was updated
{% enddocs %}

{% docs deel_mobility_companies_company_id %}
 Company id
{% enddocs %}

{% docs deel_mobility_companies_organization_id %}
 Organization id, external key to the deel "Organizations"
{% enddocs %}

{% docs deel_mobility_companies_company_name %}
Company name
{% enddocs %}

{% docs deel_mobility_companies_created_at %}
Timestamp when company was created
{% enddocs %}

{% docs deel_mobility_companies_updated_at %}
Timestamp when company was updated
{% enddocs %}


{% docs deel_mobility_visa_immigration_assessments__id %}
Visa immigration assessment id
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__applicant_id %}
Visa applicant id for whom the visa immigration assessment is created for, a foreign key to the visa applicant model
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments_company_id %}
Company id that has started the visa immigration assessment for an applicant, a foreign key to the companies model
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__agent_id %}
GM agent id assigned to this assessment, a foreign key to the agent model
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__customer_success_id %}
CSM profile id assigned to this assessment, a foreign key to the profiles model
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__employee_experience_id %}
EX profile id assigned to this assessment, a foreign key to the profiles model
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__status %}
Visa immigration assessment status
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__note %}
Note for the visa immigration assessment
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__created_at %}
Timestamp when visa immigration assessment was created
{% enddocs %}

{% docs deel_mobility_visa_immigration_assessments__updated_at %}
Timestamp when visa immigration assessment was updated
{% enddocs %}


{% docs deel_mobility_visa_applicant_documents__id %}
Document id
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__applicant_id %}
Applicant id who uploaded the document
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__visa_type_id %}
Visa type of the document, a foreign key to the visa type model
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__requirement_id %}
Requirement id for which document is needed
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__contractor_file_id %}
Contractor file id, external key to the deel "ContractorFiles"
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__status %}
Document status
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__expiration_date %}
Document expiration date
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__note %}
Note for the applicant document
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__created_at %}
Timestamp when visa applicant document was created
{% enddocs %}

{% docs deel_mobility_visa_applicant_documents__updated_at %}
Timestamp when visa applicant document was updated
{% enddocs %}
