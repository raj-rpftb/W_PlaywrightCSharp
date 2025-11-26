@homepage @smoke @regression
Feature: Homepage functionality
  As a user
  I want to access the practice automation website homepage
  So that I can verify the site is accessible

  @positive @critical
  Scenario: Verify homepage displays correct heading
    Given I launch the browser
    When I navigate to the homepage
    Then I should see the heading "Automation Testing Practice WebSite for QA and Developers"
