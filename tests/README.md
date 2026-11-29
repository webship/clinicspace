# Clinic Space tests

The behaviour tests of Clinic Space: Gherkin features run by
[webship-js](https://www.npmjs.com/package/webship-js) (Playwright and Cucumber)
with the Drupal steps of
[@webship-js/drupal-core-steps](https://www.npmjs.com/package/@webship-js/drupal-core-steps)
and [@webship-js/drupal-cms-steps](https://www.npmjs.com/package/@webship-js/drupal-cms-steps).
`cucumber.js` in the project root holds the configuration.

| Folder | What it holds |
| --- | --- |
| `features/` | the features (4 files, 6 scenarios) |
| `step-definitions/` | this project's own steps: the chat panel of the space |
| `recipes/clinicspace_test/` | the test fixtures: the Echo test model of Drupal AI as the chat model |
| `reports/`, `screenshots/`, `videos/` | what a run writes (not committed) |

## From nothing to a green run

### 1. A Drupal CMS site with Clinic Space, in DDEV

```bash
mkdir clinicspace-site && cd clinicspace-site
ddev config --project-type=drupal --docroot=web
ddev start
ddev composer create-project drupal/cms
ddev composer config minimum-stability dev
ddev composer require drupal/clinicspace:1.0.x-dev
ddev drush site:install drupal_cms_installer installer_site_template_form.add_ons=clinicspace --account-name=webmaster -y
```

### 2. The test accounts

The suite logs in as the accounts that `cucumber.js` lists in
`worldParameters.users`, and never creates or deletes an account: the site
build does. One a role of the space, the webmaster, and an account without a
role. Choose the passwords and keep them in your environment only:

```bash
export WEBMASTER_PASS='…' AUTHENTICATED_USER_PASS='…' CLINICMANAGER_PASS='…' DOCTOR_PASS='…' NURSE_PASS='…' RECEPTIONIST_PASS='…' CLINICPATIENT_PASS='…'
ddev drush user:password webmaster "$WEBMASTER_PASS"
ddev drush user:create authenticated_user --mail=authenticated_user@example.test --password="$AUTHENTICATED_USER_PASS"
ddev drush user:create clinicmanager --mail=clinicmanager@example.test --password="$CLINICMANAGER_PASS" && ddev drush user:role:add clinicmanager clinicmanager
ddev drush user:create doctor --mail=doctor@example.test --password="$DOCTOR_PASS" && ddev drush user:role:add doctor doctor
ddev drush user:create nurse --mail=nurse@example.test --password="$NURSE_PASS" && ddev drush user:role:add nurse nurse
ddev drush user:create receptionist --mail=receptionist@example.test --password="$RECEPTIONIST_PASS" && ddev drush user:role:add receptionist receptionist
ddev drush user:create clinicpatient --mail=clinicpatient@example.test --password="$CLINICPATIENT_PASS" && ddev drush user:role:add clinicpatient clinicpatient
```

Then the test fixtures, so the chat answers without a real AI model (the Echo
provider is in Drupal AI's test modules: set
`$settings['extension_discovery_scan_tests'] = TRUE;` in `settings.php`):

```bash
ddev drush recipe ../recipes/clinicspace/tests/recipes/clinicspace_test -y
```

### 3. Run the suite

With Node.js 24 and Yarn 4 (through Corepack):

```bash
corepack enable
yarn install
npx playwright install chromium
LAUNCH_URL=https://clinicspace-site.ddev.site yarn test
```

CI does the same on a fresh Drupal CMS: see `functional-testing (Drupal CMS)`
in `.gitlab-ci.yml`.
