*** Settings ***
Documentation    Central variable file for the Sauce Demo test project.
...              Every URL, credential and locator lives here, so a change to
...              the application only ever means editing this one file — the
...              keywords and test cases never need to be touched.


*** Variables ***
# --- Application under test -------------------------------------------------
${URL}                      https://www.saucedemo.com/
${BROWSER}                  chrome
${HEADLESS}                 ${FALSE}

# --- Waits (seconds) — SeleniumLibrary waits explicitly, never sleeps -------
${TIMEOUT}                  20s
${SHORT_TIMEOUT}            5s

# --- User credentials -------------------------------------------------------
# Published on the Sauce Demo login page itself, so these are test fixtures
# rather than secrets.
${VALID_USERNAME}           standard_user
${VALID_PASSWORD}           secret_sauce
${LOCKED_USERNAME}          locked_out_user

# Deliberately wrong credentials for the negative test case.
${INVALID_USERNAME}         invalid_user
${INVALID_PASSWORD}         wrong_password

# --- Expected values --------------------------------------------------------
${PRODUCTS_PAGE_TITLE}      Products
${INVENTORY_URL}            https://www.saucedemo.com/inventory.html
${CART_URL}                 https://www.saucedemo.com/cart.html
${ERROR_MESSAGE_TEXT}       Epic sadface: Username and password do not match any user in this service

# --- Products used by the cart and checkout test cases ----------------------
${PRODUCT_1}                Sauce Labs Backpack
${PRODUCT_2}                Sauce Labs Bike Light
${PRODUCT_3}                Sauce Labs Bolt T-Shirt

# --- Checkout details -------------------------------------------------------
${FIRST_NAME}               Shobana
${LAST_NAME}                Tester
${POSTAL_CODE}              600001

# --- Locators: login page ---------------------------------------------------
${USERNAME_FIELD}           id:user-name
${PASSWORD_FIELD}           id:password
${LOGIN_BUTTON}             id:login-button
${ERROR_MESSAGE}            css:h3[data-test='error']

# --- Locators: products (inventory) page ------------------------------------
${INVENTORY_CONTAINER}      id:inventory_container
${PAGE_TITLE}               css:span.title
${CART_LINK}                css:a.shopping_cart_link
${CART_BADGE}               css:span.shopping_cart_badge
${MENU_BUTTON}              id:react-burger-menu-btn
${LOGOUT_LINK}              id:logout_sidebar_link

# --- Locators: cart page ----------------------------------------------------
${CART_ITEM}                css:div.cart_item
${CART_ITEM_NAME}           css:div.inventory_item_name
${CART_QUANTITY}            css:div.cart_quantity
${CHECKOUT_BUTTON}          id:checkout

# --- Locators: checkout ------------------------------------------------------
${FIRST_NAME_FIELD}         id:first-name
${LAST_NAME_FIELD}          id:last-name
${POSTAL_CODE_FIELD}        id:postal-code
${CONTINUE_BUTTON}          id:continue
${SUMMARY_CONTAINER}        id:checkout_summary_container
${SUMMARY_TOTAL}            css:div.summary_total_label
${FINISH_BUTTON}            id:finish
${COMPLETE_HEADER}          css:h2.complete-header
