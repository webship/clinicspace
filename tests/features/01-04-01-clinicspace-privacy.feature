Feature: Patients see only their own records in Clinic Space
  As one of the people of the space
  I want each patient to see only their own profile and appointments
  So that what is private stays private

  The example content of the template has a profile for "Daniel Reyes".

  Scenario: A patient whose account no profile lists sees no patient
    Given I am a logged in user with the "Patient" user
     When I go to "/clinic/patients"
     Then I should see "No patient profile to show"
      And I should not see "Daniel Reyes"
     When I go to "/clinic"
     Then I should not see "Grace Okafor"
     When I go to "/grace-okafor"
     Then I should not see "walking frame"
     When I go to "/clinic/questions"
     Then I should not see "Theo"

  Scenario: The receptionist sees the patients
    Given I am a logged in user with the "Receptionist" user
     When I go to "/clinic/patients"
     Then I should see "Daniel Reyes"
