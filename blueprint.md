# Project Blueprint

## Overview

This document outlines the plan, features, and design of the Flutter application.

## Current Plan

1.  **Implement User Authentication**: 
    *   Connect the app to Firebase.
    *   Implement login functionality in `login_screen.dart`.
    *   Upon successful login, check if the user has the 'admin' role in Firestore.
    *   If the user is an admin, navigate to a dedicated `AdminScreen`.
2.  **Create Admin Screen**: Build the initial admin screen with a `TabBar` containing three tabs:
    *   Tab 1: Kênh (Channels)
    *   Tab 2: Nhân Viên (Employees)
    *   Tab 3: Duyệt (Approve)


## Implemented Features

*   Initial project setup.
*   `google_fonts` package added.
*   Responsive Login and Registration screens UI created.