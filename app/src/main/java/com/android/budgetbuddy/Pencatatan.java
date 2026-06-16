package com.android.budgetbuddy;

import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;
import androidx.annotation.NonNull;

import android.content.Intent;

import android.app.DatePickerDialog;
import android.os.Bundle;
import android.view.View;
import android.widget.DatePicker;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.Toast;
import android.widget.ArrayAdapter;
import android.widget.AutoCompleteTextView;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseUser;
import com.google.firebase.firestore.DocumentReference;
import com.google.firebase.firestore.FirebaseFirestore;
import com.google.android.gms.tasks.OnFailureListener;
import com.google.android.gms.tasks.OnSuccessListener;
import com.google.firebase.firestore.CollectionReference;
import com.google.firebase.firestore.QuerySnapshot;


import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

public class Pencatatan extends AppCompatActivity {

    private SimpleDateFormat dateFormatter;
    private EditText editTextTanggal, editTextKategori, editTextNominal, editTextCatatan;
    private Button buttonPemasukan, buttonPengeluaran, btnSimpan;
    private ImageView calender, back;
    private String user;
    private boolean isPemasukanSelected = false;
    private boolean isPengeluaranSelected = false;

    private FirebaseFirestore db;
    private FirebaseAuth firebaseAuth;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_pencatatan);

        dateFormatter = new SimpleDateFormat("dd/MM/yyyy", Locale.US);

        editTextTanggal = findViewById(R.id.editTextTanggal);
        editTextKategori = findViewById(R.id.editTextKategori);
        editTextNominal = findViewById(R.id.editTextNominal);
        editTextCatatan = findViewById(R.id.editTextCatatn);
        buttonPemasukan = findViewById(R.id.pemasukan);
        buttonPengeluaran = findViewById(R.id.pengeluaran);
        back = findViewById(R.id.btnback);
        btnSimpan = findViewById(R.id.btnSimpan);
        calender = findViewById(R.id.calender);
        String[] pilihan = {"Transportasi", "Konsumsi", "Gaji", "Tabungan","Kesehatan", "Lain-lain"};
        ArrayAdapter<String> adapter = new ArrayAdapter<>(this, android.R.layout.simple_dropdown_item_1line, pilihan);
        AutoCompleteTextView autoCompleteTextView = findViewById(R.id.editTextKategori);
        autoCompleteTextView.setAdapter(adapter);
        AutoCompleteTextView editTextKategori = findViewById(R.id.editTextKategori);
        editTextKategori.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                editTextKategori.showDropDown();
            }
        });
        db = FirebaseFirestore.getInstance();
        firebaseAuth = FirebaseAuth.getInstance();

        FirebaseUser currentUser = firebaseAuth.getCurrentUser();
        if (currentUser != null) {
            user = currentUser.getEmail();
        } else {
            Intent intent = new Intent(Pencatatan.this, Login.class);
            startActivity(intent);
            finish();
        }
        back.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                startActivity(new Intent(Pencatatan.this, Home.class));
            }
        });

        buttonPemasukan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                isPemasukanSelected = true;
                isPengeluaranSelected = false;
                updateButtonState();
            }
        });

        buttonPengeluaran.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                isPengeluaranSelected = true;
                isPemasukanSelected = false;
                updateButtonState();
            }
        });

        btnSimpan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                simpanData();
            }
        });

        editTextTanggal.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showDateDialog();
            }
        });

        calender.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showDateDialog();
            }
        });

        updateButtonState();
    }

    private void showDateDialog() {
        Calendar newCalendar = Calendar.getInstance();
        DatePickerDialog datePickerDialog = new DatePickerDialog(this, new DatePickerDialog.OnDateSetListener() {

            @Override
            public void onDateSet(DatePicker view, int year, int monthOfYear, int dayOfMonth) {
                Calendar newDate = Calendar.getInstance();
                newDate.set(year, monthOfYear, dayOfMonth);
                editTextTanggal.setText(dateFormatter.format(newDate.getTime()));
            }

        }, newCalendar.get(Calendar.YEAR), newCalendar.get(Calendar.MONTH), newCalendar.get(Calendar.DAY_OF_MONTH));

        datePickerDialog.show();
    }

    private void simpanData() {
        // Mendapatkan referensi koleksi "transaksi"
        final CollectionReference transaksiRef = db.collection("transaksi");

        // Menentukan jenis transaksi
        String jenis = isPemasukanSelected ? "Pemasukan" : "Pengeluaran";
        String tanggal = editTextTanggal.getText().toString();
        String nominal = editTextNominal.getText().toString();
        String kategori = editTextKategori.getText().toString();
        String catatan = editTextCatatan.getText().toString();

        // Memeriksa jika semua kolom diisi
        if (!tanggal.isEmpty() && !nominal.isEmpty() && !kategori.isEmpty() && !catatan.isEmpty()) {
            // Mendapatkan jumlah dokumen saat ini dalam koleksi "transaksi"
            transaksiRef.get().addOnSuccessListener(new OnSuccessListener<QuerySnapshot>() {
                @Override
                public void onSuccess(QuerySnapshot queryDocumentSnapshots) {
                    int jumlahDokumen = queryDocumentSnapshots.size();

                    // Menentukan nama dokumen berikutnya


                    // Membuat objek data untuk disimpan
                    Map<String, Object> data = new HashMap<>();
                    data.put("Jenis", jenis);
                    data.put("Tanggal", tanggal);
                    data.put("Nominal", Integer.parseInt(nominal));
                    data.put("Kategori", kategori);
                    data.put("Catatan", catatan);
                    data.put("User", user); // Menggunakan nilai user yang sudah diupdate dengan email pengguna yang login

                    // Menyimpan data dengan nama dokumen yang ditentukan
                    transaksiRef.document()
                            .set(data)
                            .addOnSuccessListener(new OnSuccessListener<Void>() {
                                @Override
                                public void onSuccess(Void aVoid) {
                                    Toast.makeText(Pencatatan.this, "Data berhasil disimpan", Toast.LENGTH_SHORT).show();
                                    finish(); // Menutup aktivitas setelah data berhasil disimpan
                                }
                            })
                            .addOnFailureListener(new OnFailureListener() {
                                @Override
                                public void onFailure(@NonNull Exception e) {
                                    Toast.makeText(Pencatatan.this, "Gagal menyimpan data", Toast.LENGTH_SHORT).show();
                                }
                            });
                }
            });

        } else {
            Toast.makeText(this, "Mohon lengkapi semua kolom", Toast.LENGTH_SHORT).show();
        }
    }


    private void updateButtonState() {
        if (isPemasukanSelected) {
            buttonPemasukan.setBackgroundTintList(ContextCompat.getColorStateList(this, R.color.selected_green));
            buttonPengeluaran.setBackgroundTintList(ContextCompat.getColorStateList(this, R.color.normal_red));
        } else if (isPengeluaranSelected) {
            buttonPemasukan.setBackgroundTintList(ContextCompat.getColorStateList(this, R.color.normal_green));
            buttonPengeluaran.setBackgroundTintList(ContextCompat.getColorStateList(this, R.color.selected_red));
        } else {
            buttonPemasukan.setBackgroundTintList(ContextCompat.getColorStateList(this, R.color.normal_green));
            buttonPengeluaran.setBackgroundTintList(ContextCompat.getColorStateList(this, R.color.normal_red));
        }
    }
}