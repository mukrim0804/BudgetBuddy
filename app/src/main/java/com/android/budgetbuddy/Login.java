package com.android.budgetbuddy;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;

import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.Toast;

import com.google.android.gms.tasks.OnCompleteListener;
import com.google.android.gms.tasks.Task;
import com.google.firebase.auth.AuthResult;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseUser;
import com.google.firebase.firestore.DocumentSnapshot;
import com.google.firebase.firestore.FirebaseFirestore;

import java.util.HashMap;

public class Login extends AppCompatActivity {
    EditText editTextEmail;
    EditText editTextPassword;
    Button tombolLogin;
    Button tombolRegister;
    Button tombolLupa;

    FirebaseAuth firebaseAuth;
    FirebaseFirestore db;

    private String loggedInUserName;
    private SharedPreferences sharedPreferences;

    public void onBackPressed() {
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_login);

        editTextEmail = findViewById(R.id.editTextEmail);
        editTextPassword = findViewById(R.id.editTextPass);
        tombolLogin = findViewById(R.id.btnLogin);
        tombolRegister = findViewById(R.id.btnRegist);
        tombolLupa = findViewById(R.id.btnLupass);

        firebaseAuth = FirebaseAuth.getInstance();
        db = FirebaseFirestore.getInstance();

        sharedPreferences = getSharedPreferences("BudgetBuddyPrefs", MODE_PRIVATE);

        checkAutoLogin();

        tombolLogin.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                loginUser();
            }
        });

        tombolRegister.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                startActivity(new Intent(Login.this, Register.class));
            }
        });

        tombolLupa.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                Intent i = new Intent(Login.this, LupaPass.class);
                startActivity(i);
            }
        });
    }

    private void checkAutoLogin() {
        String email = sharedPreferences.getString("email", null);
        String password = sharedPreferences.getString("password", null);

        if (email != null && password != null) {
            editTextEmail.setText(email);
            editTextPassword.setText(password);
            loginUser();
        }
    }

    private void loginUser() {
        String email = editTextEmail.getText().toString().trim();
        String password = editTextPassword.getText().toString().trim();

        if (TextUtils.isEmpty(email)) {
            Toast.makeText(this, "Masukkan email", Toast.LENGTH_SHORT).show();
            return;
        }

        if (TextUtils.isEmpty(password)) {
            Toast.makeText(this, "Masukkan password", Toast.LENGTH_SHORT).show();
            return;
        }

        firebaseAuth.signInWithEmailAndPassword(email, password)
                .addOnCompleteListener(new OnCompleteListener<AuthResult>() {
                    @Override
                    public void onComplete(@NonNull Task<AuthResult> task) {
                        if (task.isSuccessful()) {
                            FirebaseUser currentUser = firebaseAuth.getCurrentUser();
                            if (currentUser != null) {
                                loggedInUserName = currentUser.getEmail();
                                String userId = currentUser.getUid();
                                saveCredentials(email, password);
                                // Ambil data pengguna dari Firestore
                                db.collection("Users").document(userId).get()
                                        .addOnCompleteListener(new OnCompleteListener<DocumentSnapshot>() {
                                            @Override
                                            public void onComplete(@NonNull Task<DocumentSnapshot> task) {
                                                if (task.isSuccessful()) {
                                                    DocumentSnapshot document = task.getResult();
                                                    if (document.exists()) {
                                                        // Pengguna berhasil login, arahkan ke halaman Home
                                                        startActivity(new Intent(Login.this, Home.class));
                                                        finish();
                                                    } else {
                                                        // Tambahkan pengguna ke Firestore dengan nama pengguna yang sudah disimpan
                                                        addUserToFirestore(userId);
                                                    }
                                                } else {
                                                    // Gagal mengambil data pengguna dari Firestore
                                                    Toast.makeText(Login.this, "Gagal mendapatkan data pengguna", Toast.LENGTH_SHORT).show();
                                                }
                                            }
                                        });
                            }
                        } else {
                            // Gagal login
                            Toast.makeText(Login.this, "Login gagal. Coba lagi!.", Toast.LENGTH_SHORT).show();
                        }
                    }
                });
    }

    private void saveCredentials(String email, String password) {
        SharedPreferences.Editor editor = sharedPreferences.edit();
        editor.putString("email", email);
        editor.putString("password", password);
        editor.apply();
    }

    private void addUserToFirestore(String userId) {
        // Tambahkan pengguna ke Firestore dengan nama pengguna yang sudah disimpan
        db.collection("Users").document(userId).set(new HashMap<String, Object>() {{
                    put("username", loggedInUserName);
                }})
                .addOnCompleteListener(new OnCompleteListener<Void>() {
                    @Override
                    public void onComplete(@NonNull Task<Void> task) {
                        if (task.isSuccessful()) {
                            // Pengguna berhasil ditambahkan, arahkan ke halaman Home
                            startActivity(new Intent(Login.this, Home.class));
                            finish();
                        } else {
                            // Gagal menambahkan pengguna
                            Toast.makeText(Login.this, "Gagal menambahkan pengguna: " + task.getException().getMessage(), Toast.LENGTH_SHORT).show();
                        }
                    }
                });
    }
}
