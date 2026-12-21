Feature: Suspensions and Bans

  Scenario: Suspended user is informed of suspension upon login
    Given the user "mrparis" exists and is activated
      And the user "mrparis" is suspended
      And I am logged in as "mrparis"
    Then I should see "Successfully logged in."
      And I should see "Your account has been suspended until"
      And I should see "You cannot post, edit, or delete content until your suspension has ended."
      But I should not see "banned"

  Scenario: Users suspended on 2024-01-11 before the unban threshold can see they will be unbanned on 2024-02-10
    Given the user "mrparis" exists and is activated
      And it is currently 2024-01-11 01:00 AM
      And the user "mrparis" is suspended
      And I am logged in as "mrparis"
    Then I should see "suspended until Sat 10 Feb 2024"

  Scenario: Users suspended on 2024-01-11 after the unban threshold can see they will be unbanned on 2024-02-11
      Given the user "mrparis" exists and is activated
        And it is currently 2024-01-11 08:00 PM
        And the user "mrparis" is suspended
        And I am logged in as "mrparis"
      Then I should see "suspended until Sun 11 Feb 2024"

  Scenario: Banned user is informed of ban upon login
    Given the following activated user exists
      | login   | password | banned |
      | baduser | password | true   |
    When I am on the home page
      And I fill in "Username or email:" with "baduser"
      And I fill in "Password:" with "password"
      And I press "Log In"
    Then I should see "Successfully logged in."
      And I should see "You'll stay logged in for 2 weeks even if you close your browser"
      And I should see "Your account has been banned. You are not permitted to post or edit content on AO3."
      But I should not see "suspended"
