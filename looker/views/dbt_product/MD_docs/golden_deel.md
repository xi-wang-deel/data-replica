---

navigation:
  - title: Golden Deel
  - section: 1 - Introduction
  - section: 2 - Tables & Views
  - section: 3 - FAQs
  - section: 4 - Glossary
  - section: 5 - References
  - section: 6 - Contact Information
  - section: 7 - Feedback

---

<html>

<h1> <i><a href="https://deel.cloud.looker.com/explore/product/golden_deel" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Golden Deel</a></i> - User Guide </h1>
<body>

<nav>
    <ul>
        <li><a href="#introduction">1 - Introduction</a></li>
        <li><a href="#explore-tables">2 - Tables & Views</a></li>
        <li><a href="#faqs">3 - Frequently Asked Questions (FAQs)</a></li>
        <li><a href="#glossary">4 - Glossary</a></li>
        <li><a href="#references">5 - References</a></li>
        <li><a href="#contact">6 - Contact Information</a></li>
        <li><a href="#feedback">7 - Feedback and Improvement</a></li>
    </ul>
</nav>



<h2 id="introduction">1 - Introduction:</h2>
<br><u><strong>Description:</strong></u> Model to monitor feature adoption across multiple contract types per organization.
<br><u><strong>Use Case:</strong></u> To track feature adoption per organization.
<br><u><strong>Project Slack Channel:</strong></u> <a href="https://letsdeel.slack.com/archives/C05QY4Y3P3L" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Golden Deel Slack channel</a>
<br><u><strong>Business Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U056LKZP1BN" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Markiyan Matsekh</a>
<a href="https://letsdeel.slack.com/team/U044R301STC" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Tal Tuchman</a>
<br><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U05LV737LSV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Luiza Milene</a>
<a href="https://letsdeel.slack.com/team/U02GBLE1P1Q" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Maciej Szturo</a>

<h2 id="explore-tables">2 - Tables & Views:</h2>
<p><H4><u><strong>Main Table:</strong></u> Golden Deel</H4>
<br><strong>Equipment:</strong> Feature tracked on contract level for all contract types. Number of contracts with at least one equipment. Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: <10% contracts</li>
  <li>adopted: >= 10% contracts</li>

<br><br><strong>Workflows:</strong> Feature tracked on organization level. Number of organizations with at least one worfklow. Thresholds:
  <li>no_adoption: 0 workflows</li>
  <li>early_adoption: < 2 workflows</li>
  <li>adopted: >= 2 workflows</li>

<br><br><strong>Autopay:</strong> Feature tracked on contract level for all contract types. Number of contracts with at least one invoice paid with automation. Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: <30% contracts</li>
  <li>adopted: >= 30% contracts</li>

<br><br><strong>Documents:</strong> Feature tracked on contract level for all contract types. Number of contracts with at least one invoice paid with automation. Thresholds:
  <li>no_adoption: 0%</li>
  <li>early_adoption: <2% contracts</li>
  <li>adopted: >2% contracts</li>

<br><br><strong>Org Chart:</strong> Feature tracked on organization level. Thresholds set by product in backend based on % workers with direct manager assigned. Thresholds:
  <li>no_adoption: <85%</li>
  <li>adopted: >=85% of workers with a direct manager assigned</li>

<br><br><strong>Deel HR:</strong> Feature tracked on organization level.Thresholds set by product in backend based on all Orgs workforce added to Deel. Thresholds:
  <li>no_adoption: somebody not added to Deel HR</li>
  <li>adopted: all workforce added to Deel</li>


<br><br><strong>Active contracts:</strong> Currently active contracts of a given type per organisation. Definitions of active contracts are available under this link:
<a href="https://docs.google.com/document/d/1HkM1Vo3c27ekheivobUVoaseitcItxmccpxnCXoTzN4/edit?usp=sharing" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/thumb/6/66/Google_Docs_2020_Logo.svg/800px-Google_Docs_2020_Logo.svg.png" height=16 width=16>All Contracts activity definitions</a>
</p>

<p><H4><u><strong>Joined Tables:</strong></u> Organizations</H4>
<br>Contains all details about organization.
</p>

<p><H4><u><strong>Relevant Metrics:</strong></u></H4></p>
<p><br><u><strong>Pct Active Contracts with Autopay:</strong></u>
<br>Calculates the ratio between:
<br>A) Active contracts with autopay (at least one invoice paid with automation)
<br>B) Active contracts
</p>

<p><br><u><strong>Pct Active Contracts with Equipment:</strong></u>
<br>Calculates the ratio between:
<br>A) Active contracts with equipment (at least one recorded equipment per contract)
<br>B) Active contracts
</p>

<p><br><u><strong>Pct Active Contracts with Documents:</strong></u>
<br>Calculates the ratio between:
<br>A) Active contracts with documents (at least one document engagement per contract)
<br>B) Active contracts
</p>




<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>
<p>- No questions yet</p>


<h2 id="glossary">4 - Glossary:</h2>
<p>IC: Individual Contributor (contract types: pay_as_you_go_time_based, ongoing_time_based, payg_milestones, payg_tasks)</p>

<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_data_dictionary::data-dictionary/models/product/explores/golden_deel" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Data Dictionary</a> - Only for Users with Explore Access</p>


<h2 id="references">5 - References:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Looker Diagram</a> - Only for Users with Explore Access </p>
<p> <a href="https://dbt-docs.deel.tools/index.html#!/overview" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16>dbt Docs</a> </p>


<h2 id="contact">6 - Contact Information:</h2>
<p> <a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>Data Team Service Desk</a> </p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


</body>
</html>
