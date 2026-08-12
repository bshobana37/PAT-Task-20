*** Settings ***
Documentation    Reusable, keyword-driven keywords for the Sauce Demo
...              e-commerce application.
...
...              Each keyword is a complete business action — "Login With Valid
...              Credentials", "Add Product To Cart", "Verify Product Is Listed
...              In Cart" — so the test cases read as plain English and contain
...              no locators at all.
...
...              Libraries used:
...                SeleniumLibrary — all browser interaction
...                BuiltIn         — standard operations (Should Be Equal,
...                                  Should Contain, Log, Get Length)
...                Collections     — list assertions in the cart and summary
...                String          — building the add-to-cart locator from a
...                                  product name (Convert To Lower Case,
...                                  Replace String)

Library          SeleniumLibrary
Library          BuiltIn
Library          Collections
Library          String
Resource         variables.robot


*** Keywords ***
# ===========================================================================
# Browser lifecycle
# ===========================================================================
Open Browser To Sauce Demo
    [Documentation]    Launches the browser, navigates to Sauce Demo and waits
    ...                for the login form. Honours the ${HEADLESS} switch so
    ...                the same suite runs locally or on a build server.
    IF    ${HEADLESS}
        Open Browser    ${URL}    ${BROWSER}
        ...    options=add_argument("--headless=new");add_argument("--window-size=1920,1080")
    ELSE
        Open Browser    ${URL}    ${BROWSER}
        Maximize Browser Window
    END
    Set Selenium Timeout    ${TIMEOUT}
    Wait Until Element Is Visible    ${USERNAME_FIELD}    ${TIMEOUT}
    Log    Browser opened at ${URL}

Close The Browser
    [Documentation]    Test teardown — always releases the browser, even when
    ...                a test has failed.
    Close All Browsers
    Log    Browser closed

Click Element With JavaScript
    [Documentation]    Clicks an element by dispatching a JavaScript click.
    ...
    ...                Sauce Demo is a React application, and in recent headless
    ...                Chrome builds a native WebDriver click on its buttons is
    ...                silently swallowed — the click appears to succeed but no
    ...                React handler fires. Dispatching the click through
    ...                JavaScript is handled reliably by React, so every
    ...                state-changing click in this suite goes through here.
    [Arguments]    ${locator}
    Wait Until Element Is Visible    ${locator}    ${TIMEOUT}
    ${element}=    Get WebElement    ${locator}
    Execute JavaScript    arguments[0].click();    ARGUMENTS    ${element}

Input Text With JavaScript
    [Documentation]    Sets an input's value through React's native value
    ...                setter and fires an 'input' event.
    ...
    ...                Same root cause as the JavaScript click: on the checkout
    ...                form, keystrokes sent by the WebDriver are discarded when
    ...                React remounts the input, leaving the field empty and the
    ...                form complaining that the name is required. Assigning the
    ...                value through the prototype's setter and dispatching the
    ...                event is what React itself listens for, so the value
    ...                sticks.
    [Arguments]    ${locator}    ${text}
    Wait Until Element Is Visible    ${locator}    ${TIMEOUT}
    ${element}=    Get WebElement    ${locator}
    Execute JavaScript
    ...    const el = arguments[0], val = arguments[1];
    ...    const setter = Object.getOwnPropertyDescriptor(
    ...        window.HTMLInputElement.prototype, 'value').set;
    ...    setter.call(el, val);
    ...    el.dispatchEvent(new Event('input', {bubbles: true}));
    ...    el.dispatchEvent(new Event('change', {bubbles: true}));
    ...    ARGUMENTS    ${element}    ${text}

# ===========================================================================
# Login
# ===========================================================================
Enter Username
    [Documentation]    Types the given username into the username field.
    [Arguments]    ${username}
    Wait Until Element Is Visible    ${USERNAME_FIELD}    ${TIMEOUT}
    Clear Element Text    ${USERNAME_FIELD}
    SeleniumLibrary.Input Text    ${USERNAME_FIELD}    ${username}

Enter Password
    [Documentation]    Types the given password into the password field.
    ...                The library keyword is fully qualified because a custom
    ...                keyword named "Input Password" would shadow it.
    [Arguments]    ${password}
    Wait Until Element Is Visible    ${PASSWORD_FIELD}    ${TIMEOUT}
    Clear Element Text    ${PASSWORD_FIELD}
    SeleniumLibrary.Input Password    ${PASSWORD_FIELD}    ${password}

Submit Login Form
    [Documentation]    Clicks the LOGIN button to submit the credentials.
    Click Element With JavaScript    ${LOGIN_BUTTON}
    Log    Login form submitted

Login With Credentials
    [Documentation]    Complete login flow for any username / password pair,
    ...                composed from the three smaller keywords above.
    [Arguments]    ${username}    ${password}
    Enter Username    ${username}
    Enter Password    ${password}
    Submit Login Form

Login With Valid Credentials
    [Documentation]    Logs in as the standard demo user.
    Login With Credentials    ${VALID_USERNAME}    ${VALID_PASSWORD}

Login With Invalid Credentials
    [Documentation]    Attempts a login with deliberately wrong credentials.
    Login With Credentials    ${INVALID_USERNAME}    ${INVALID_PASSWORD}

# ===========================================================================
# Login verification
# ===========================================================================
Verify User Is On Products Page
    [Documentation]    Confirms a successful login: the inventory container is
    ...                rendered, the heading reads "Products" and the browser
    ...                is on the /inventory.html route.
    Wait Until Element Is Visible    ${INVENTORY_CONTAINER}    ${TIMEOUT}
    ${title}=    Get Text    ${PAGE_TITLE}
    Should Be Equal    ${title}    ${PRODUCTS_PAGE_TITLE}
    ...    msg=Expected the page heading to be '${PRODUCTS_PAGE_TITLE}'
    ${url}=    Get Location
    Should Contain    ${url}    inventory.html
    ...    msg=The browser did not navigate to the products page
    Log    Login verified: the user is on the Products page

Verify Error Message Is Displayed
    [Documentation]    Confirms a rejected login shows the expected error
    ...                banner and that the inventory was never rendered.
    Wait Until Element Is Visible    ${ERROR_MESSAGE}    ${TIMEOUT}
    ${message}=    Get Text    ${ERROR_MESSAGE}
    Should Contain    ${message}    do not match
    ...    msg=Unexpected error message: '${message}'
    Page Should Not Contain Element    ${INVENTORY_CONTAINER}
    Log    Error message correctly displayed: ${message}

# ===========================================================================
# Cart operations
# ===========================================================================
Add Product To Cart
    [Documentation]    Adds a named product to the cart by building the
    ...                button's data-test attribute from the product name,
    ...                e.g. "Sauce Labs Backpack" -> add-to-cart-sauce-labs-backpack
    [Arguments]    ${product_name}
    ${slug}=    Convert To Lower Case    ${product_name}
    ${slug}=    Replace String    ${slug}    ${SPACE}    -
    Click Element With JavaScript    css:button[data-test='add-to-cart-${slug}']
    Log    Added to cart: ${product_name}

Verify Cart Badge Shows
    [Documentation]    Checks the number on the cart icon matches the expected
    ...                count of items.
    [Arguments]    ${expected_count}
    Wait Until Element Is Visible    ${CART_BADGE}    ${TIMEOUT}
    ${badge}=    Get Text    ${CART_BADGE}
    Should Be Equal As Integers    ${badge}    ${expected_count}
    ...    msg=The cart badge shows ${badge} but ${expected_count} was expected
    Log    Cart badge correctly shows ${expected_count}

Open The Cart
    [Documentation]    Opens the cart page and waits for it to render.
    Click Element With JavaScript    ${CART_LINK}
    Wait Until Location Contains    cart.html    ${TIMEOUT}
    Wait Until Element Is Visible    ${CART_ITEM}    ${TIMEOUT}
    Log    Cart page opened

Verify Product Is Listed In Cart
    [Documentation]    Confirms a named product appears among the cart items.
    [Arguments]    ${product_name}
    Wait Until Element Is Visible    ${CART_ITEM}    ${TIMEOUT}
    ${names}=    Get Cart Item Names
    List Should Contain Value    ${names}    ${product_name}
    ...    msg=The cart does not list '${product_name}'; it holds ${names}
    Log    Verified in cart: ${product_name}

Get Cart Item Names
    [Documentation]    Returns the names of every product currently in the
    ...                cart, as a list.
    ${elements}=    Get WebElements    ${CART_ITEM_NAME}
    ${names}=    Create List
    FOR    ${element}    IN    @{elements}
        ${text}=    Get Text    ${element}
        Append To List    ${names}    ${text}
    END
    RETURN    ${names}

Verify Cart Contains Number Of Items
    [Documentation]    Confirms the cart holds exactly the expected number of
    ...                distinct products.
    [Arguments]    ${expected_count}
    ${items}=    Get WebElements    ${CART_ITEM}
    ${actual}=    Get Length    ${items}
    Should Be Equal As Integers    ${actual}    ${expected_count}
    ...    msg=The cart holds ${actual} items but ${expected_count} were expected
    Log    The cart correctly holds ${expected_count} item(s)

Verify Each Item Quantity Is
    [Documentation]    Confirms every line in the cart or summary shows the
    ...                expected quantity.
    [Arguments]    ${expected_quantity}
    ${quantities}=    Get WebElements    ${CART_QUANTITY}
    FOR    ${quantity}    IN    @{quantities}
        ${value}=    Get Text    ${quantity}
        Should Be Equal As Integers    ${value}    ${expected_quantity}
        ...    msg=Found quantity ${value} where ${expected_quantity} was expected
    END
    Log    Every line shows a quantity of ${expected_quantity}

# ===========================================================================
# Checkout
# ===========================================================================
Proceed To Checkout
    [Documentation]    Clicks CHECKOUT and waits for the customer information
    ...                form to appear.
    Click Element With JavaScript    ${CHECKOUT_BUTTON}
    Wait Until Element Is Visible    ${FIRST_NAME_FIELD}    ${TIMEOUT}
    Log    Checkout started

Fill Checkout Information
    [Documentation]    Completes the customer information step and continues
    ...                to the order summary.
    [Arguments]    ${first_name}    ${last_name}    ${postal_code}
    Input Text With JavaScript    ${FIRST_NAME_FIELD}    ${first_name}
    Input Text With JavaScript    ${LAST_NAME_FIELD}    ${last_name}
    Input Text With JavaScript    ${POSTAL_CODE_FIELD}    ${postal_code}
    Click Element With JavaScript    ${CONTINUE_BUTTON}
    Wait Until Element Is Visible    ${SUMMARY_CONTAINER}    ${TIMEOUT}
    Log    Checkout information submitted for ${first_name} ${last_name}

Verify Checkout Summary Contains Product
    [Documentation]    Confirms a named product appears in the checkout
    ...                summary — the same locators serve the cart and the
    ...                summary because Sauce Demo reuses the markup.
    [Arguments]    ${product_name}
    Wait Until Element Is Visible    ${SUMMARY_CONTAINER}    ${TIMEOUT}
    ${names}=    Get Cart Item Names
    List Should Contain Value    ${names}    ${product_name}
    ...    msg=The checkout summary does not list '${product_name}'
    Log    Verified in the checkout summary: ${product_name}

Verify Checkout Summary Shows Total
    [Documentation]    Confirms the summary displays a monetary total.
    Wait Until Element Is Visible    ${SUMMARY_TOTAL}    ${TIMEOUT}
    ${total}=    Get Text    ${SUMMARY_TOTAL}
    Should Contain    ${total}    $
    ...    msg=The checkout summary shows no total: '${total}'
    Log    Checkout summary total: ${total}
