@login @smoke @regression
Feature: Login functionality
  As a user
  I want to log in to the practice automation website
  So that I can access my account

  @positive @critical
  Scenario: Successful login with valid credentials
    Given I launch the browser
    And I navigate to the login page
    Then the login page should be displayed
    When I enter username "practice" and password "SuperSecretPassword!"
    And I click the login button
    Then I should be redirected to the secure page
    And I should see the success message "You logged into a secure area!"
    And the Logout button should be visible
