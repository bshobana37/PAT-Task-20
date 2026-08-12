*** Settings ***
Documentation    Test suite for the Sauce Demo e-commerce application
...              (https://www.saucedemo.com/).
...
...              The suite is keyword-driven: every step is a business action
...              defined in resources/keywords.robot, so these test cases hold
...              no locators, no waits and no browser calls.

Resource         ../resources/keywords.robot
Test Setup       Open Browser To Sauce Demo
Test Teardown    Close The Browser
Force Tags       saucedemo


*** Test Cases ***
Test Case 1 - Login With Valid Credentials
    [Documentation]    Logs in as standard_user / secret_sauce and verifies
    ...                that the user lands on the products page.
    [Tags]    positive    smoke    login
    Login With Valid Credentials
    Verify User Is On Products Page

Test Case 2 - Login With Invalid Credentials Shows Error
    [Documentation]    Attempts a login with invalid credentials and verifies
    ...                that an appropriate error message is displayed.
    [Tags]    negative    login
    Login With Invalid Credentials
    Verify Error Message Is Displayed

Test Case 3 - Add A Product To The Cart
    [Documentation]    After logging in with valid credentials, adds a product
    ...                to the cart and verifies the product is correctly listed
    ...                in the cart.
    [Tags]    positive    cart
    Login With Valid Credentials
    Verify User Is On Products Page
    Add Product To Cart    ${PRODUCT_1}
    Verify Cart Badge Shows    1
    Open The Cart
    Verify Cart Contains Number Of Items    1
    Verify Product Is Listed In Cart    ${PRODUCT_1}

Test Case 4 - Checkout With Multiple Products
    [Documentation]    Logs in, adds multiple products to the cart and proceeds
    ...                to the checkout page, then verifies that the correct
    ...                items and quantities are listed in the checkout summary.
    [Tags]    positive    cart    checkout    end-to-end
    Login With Valid Credentials
    Verify User Is On Products Page

    # Add three products to the cart.
    Add Product To Cart    ${PRODUCT_1}
    Add Product To Cart    ${PRODUCT_2}
    Add Product To Cart    ${PRODUCT_3}
    Verify Cart Badge Shows    3

    # Review the cart before checking out.
    Open The Cart
    Verify Cart Contains Number Of Items    3

    # Proceed through checkout to the order summary.
    Proceed To Checkout
    Fill Checkout Information    ${FIRST_NAME}    ${LAST_NAME}    ${POSTAL_CODE}

    # The summary must list every product, each with a quantity of 1.
    Verify Checkout Summary Contains Product    ${PRODUCT_1}
    Verify Checkout Summary Contains Product    ${PRODUCT_2}
    Verify Checkout Summary Contains Product    ${PRODUCT_3}
    Verify Each Item Quantity Is    1
    Verify Checkout Summary Shows Total
