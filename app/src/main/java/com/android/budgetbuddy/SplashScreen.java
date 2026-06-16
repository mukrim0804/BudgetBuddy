package com.android.budgetbuddy;

import androidx.appcompat.app.AppCompatActivity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.os.Handler;

public class SplashScreen extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_splash_screen);

        new Handler().postDelayed(new Runnable() {
            @Override
            public void run() {
                checkAutoLogin();
            }
        }, 3000);
    }

    private void checkAutoLogin() {
        SharedPreferences sharedPreferences = getSharedPreferences("BudgetBuddyPrefs", MODE_PRIVATE);
        String email = sharedPreferences.getString("email", null);
        String password = sharedPreferences.getString("password", null);

        if (email != null && password != null) {
            // Credentials found, redirect to Home activity
            Intent intent = new Intent(SplashScreen.this, Home.class);
            startActivity(intent);
        } else {
            // No credentials found, redirect to Login activity
            Intent intent = new Intent(SplashScreen.this, Login.class);
            startActivity(intent);
        }
        finish();
    }
}
