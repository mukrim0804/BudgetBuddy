package com.android.budgetbuddy;

import androidx.appcompat.app.AppCompatActivity;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import android.view.MenuItem;
import android.widget.Toast;

import androidx.appcompat.widget.PopupMenu;


import android.app.DatePickerDialog;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.DatePicker;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Toast;
import android.view.MenuItem;
import android.content.SharedPreferences;
import android.content.Context;
import android.text.SpannableStringBuilder;
import android.text.style.ImageSpan;
import android.text.Spannable;
import android.graphics.drawable.Drawable;

import androidx.core.graphics.drawable.DrawableCompat;

import android.graphics.Color;

import com.android.budgetbuddy.PopupMenuHelper;


import com.google.firebase.firestore.FirebaseFirestore;
import com.google.firebase.firestore.QueryDocumentSnapshot;
import com.google.firebase.firestore.QuerySnapshot;
import com.google.firebase.auth.FirebaseAuth;
import com.google.android.gms.tasks.OnCompleteListener;
import com.google.android.gms.tasks.Task;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Locale;
import java.util.ArrayList;
import java.util.List;

import android.util.Log;


public class Home extends AppCompatActivity {

    private DatePickerDialog datePickerDialog;
    private TransactionAdapter adapter;

    private SimpleDateFormat dateFormatter;
    private TextView tvDateResult, tvTotalPemasukan, tvTotalPengeluaran;
    private ImageView btnKiri;
    private ImageView btnKanan;
    private Button ButtonAdd;

    private RecyclerView recyclerView;
    private AdapterMingguan adapterMingguan;
    private List<Transaction> transactionList;
    private FirebaseFirestore db;
    private FirebaseAuth firebaseAuth;
    private String loggedInUserName;

    public void onBackPressed() {
    }

    private void calculateTotal() {
        double totalPemasukan = 0;
        double totalPengeluaran = 0;

        for (Transaction transaction : transactionList) {
            if (transaction.getJenis().equals("Pemasukan")) {
                totalPemasukan += transaction.getNominal();
            } else if (transaction.getJenis().equals("Pengeluaran")) {
                totalPengeluaran += transaction.getNominal();
            }
        }

        // Set text pada TextView total pemasukan dan pengeluaran
        tvTotalPemasukan.setText("Rp " + totalPemasukan);
        tvTotalPengeluaran.setText("Rp " + totalPengeluaran);
    }

    public void updateCategoryTotals(List<Transaction> filteredTransactions) {
        double totalPemasukan = 0;
        double totalPengeluaran = 0;

        for (Transaction transaction : filteredTransactions) {
            if (transaction.getJenis().equals("Pemasukan")) {
                totalPemasukan += transaction.getNominal();
            } else if (transaction.getJenis().equals("Pengeluaran")) {
                totalPengeluaran += transaction.getNominal();
            }
        }

        tvTotalPemasukan.setText("Rp " + totalPemasukan);
        tvTotalPengeluaran.setText("Rp " + totalPengeluaran);
    }

    private void fetchDataYearlyFromFirestore() {
        Log.d("Firestore", "Fetching yearly data from Firestore...");
        // Bersihkan transactionList
        transactionList.clear();

        // Mengambil data transaksi tahunan dari Firestore
        db.collection("transaksi")
                .whereEqualTo("User", loggedInUserName)
                .get()
                .addOnCompleteListener(new OnCompleteListener<QuerySnapshot>() {
                    @Override
                    public void onComplete(@NonNull Task<QuerySnapshot> task) {
                        if (task.isSuccessful()) {
                            // Iterasi melalui setiap dokumen
                            for (QueryDocumentSnapshot document : task.getResult()) {
                                Transaction transaction = document.toObject(Transaction.class);
                                transactionList.add(transaction);
                            }
                            // Buat adapter untuk data tahunan
                            AdapterTahunan adapterTahunan = new AdapterTahunan(Home.this, transactionList);
                            recyclerView.setAdapter(adapterTahunan);
                            Log.d("Firestore", "Yearly data retrieval successful");
                        } else {
                            Log.e("Firestore", "Error getting documents: ", task.getException());
                            Toast.makeText(Home.this, "Gagal mengambil data tahunan", Toast.LENGTH_SHORT).show();
                        }
                    }
                });
    }

    private void fetchDataMonthlyFromFirestore() {
        Log.d("Firestore", "Fetching monthly data from Firestore...");
        // Bersihkan transactionList
        transactionList.clear();

        // Mengambil data transaksi bulanan dari Firestore
        db.collection("transaksi")
                .whereEqualTo("User", loggedInUserName)
                .get()
                .addOnCompleteListener(new OnCompleteListener<QuerySnapshot>() {
                    @Override
                    public void onComplete(@NonNull Task<QuerySnapshot> task) {
                        if (task.isSuccessful()) {
                            // Iterasi melalui setiap dokumen
                            for (QueryDocumentSnapshot document : task.getResult()) {
                                Transaction transaction = document.toObject(Transaction.class);
                                transactionList.add(transaction);
                            }
                            // Buat adapter untuk data bulanan
                            AdapterBulanan adapterBulanan = new AdapterBulanan(Home.this, transactionList);
                            recyclerView.setAdapter(adapterBulanan);
                            Log.d("Firestore", "Monthly data retrieval successful");
                        } else {
                            Log.e("Firestore", "Error getting documents: ", task.getException());
                            Toast.makeText(Home.this, "Gagal mengambil data bulanan", Toast.LENGTH_SHORT).show();
                        }
                    }
                });
    }

    private void fetchDataWeeklyFromFirestore() {
        Log.d("Firestore", "Fetching weekly data from Firestore...");
        // Bersihkan transactionList
        transactionList.clear();

        // Mengambil data transaksi harian dari Firestore
        db.collection("transaksi")
                .whereEqualTo("User", loggedInUserName)
                .get()
                .addOnCompleteListener(new OnCompleteListener<QuerySnapshot>() {
                    @Override
                    public void onComplete(@NonNull Task<QuerySnapshot> task) {
                        if (task.isSuccessful()) {
                            // Iterasi melalui setiap dokumen
                            for (QueryDocumentSnapshot document : task.getResult()) {
                                Transaction transaction = document.toObject(Transaction.class);
                                transactionList.add(transaction);
                            }
                            // Buat adapter untuk data mingguan
                            AdapterMingguan adapterMingguan = new AdapterMingguan(Home.this, transactionList);
                            recyclerView.setAdapter(adapterMingguan);
                            Log.d("Firestore", "Weekly data retrieval successful");
                        } else {
                            Log.e("Firestore", "Error getting documents: ", task.getException());
                            Toast.makeText(Home.this, "Gagal mengambil data mingguan", Toast.LENGTH_SHORT).show();
                        }
                    }
                });
    }

    // Fetch and update data
    private void fetchDataFromFirestore() {
        Log.d("Firestore", "Fetching data from Firestore...");
        db.collection("transaksi")
                .whereEqualTo("User", loggedInUserName)
                .addSnapshotListener((value, error) -> {
                    if (error != null) {
                        Log.e("Firestore", "Error fetching data.", error);
                        Toast.makeText(Home.this, "Error fetching data.", Toast.LENGTH_SHORT).show();
                        return;
                    }

                    if (value != null) {
                        Log.d("Firestore", "Data retrieval successful");
                        transactionList.clear();
                        List<Transaction> newTransactions = new ArrayList<>();
                        double totalPemasukan = 0;
                        double totalPengeluaran = 0;
                        for (QueryDocumentSnapshot document : value) {
                            Transaction transaction = document.toObject(Transaction.class);
                            transaction.setId(document.getId());
                            newTransactions.add(transaction);
                            if (transaction.getJenis().equals("Pemasukan")) {
                                totalPemasukan += transaction.getNominal();
                            } else if (transaction.getJenis().equals("Pengeluaran")) {
                                totalPengeluaran += transaction.getNominal();
                            }
                        }
                        adapter.notifyDataSetChanged();
                        Log.d("Firestore", "RecyclerView updated with new data");
                        updateData(newTransactions);  // This updates the adapter and the list
                        tvTotalPemasukan.setText("Rp " + totalPemasukan);
                        tvTotalPengeluaran.setText("Rp " + totalPengeluaran);
                    }
                });

    }


    private void fetchDataFromFirestoreByDate(String date) {
        Log.d("Firestore", "Fetching data from Firestore for date: " + date);
        db.collection("transaksi")
                .whereEqualTo("User", loggedInUserName)
                .whereEqualTo("Tanggal", date)
                .addSnapshotListener((value, error) -> {
                    if (error != null) {
                        Log.e("Firestore", "Error fetching data for date: " + date, error);
                        Toast.makeText(Home.this, "Error fetching data for date: " + date, Toast.LENGTH_SHORT).show();
                        return;
                    }

                    if (value != null) {
                        Log.d("Firestore", "Data retrieval successful for date: " + date);
                        transactionList.clear();
                        List<Transaction> newTransactions = new ArrayList<>();
                        double totalPemasukan = 0;
                        double totalPengeluaran = 0;
                        for (QueryDocumentSnapshot document : value) {
                            Transaction transaction = document.toObject(Transaction.class);
                            transaction.setId(document.getId());
                            newTransactions.add(transaction);
                            if (transaction.getJenis().equals("Pemasukan")) {
                                totalPemasukan += transaction.getNominal();
                            } else if (transaction.getJenis().equals("Pengeluaran")) {
                                totalPengeluaran += transaction.getNominal();
                            }
                        }
                        adapter.setTransactions(newTransactions);
                        adapter.notifyDataSetChanged();
                        tvTotalPemasukan.setText("Rp " + totalPemasukan);
                        tvTotalPengeluaran.setText("Rp " + totalPengeluaran);
                    } else {
                        Log.e("Firestore", "No data found for date: " + date);
                        Toast.makeText(Home.this, "No data found for date: " + date, Toast.LENGTH_SHORT).show();
                    }
                });
    }



    @Override
    protected void onCreate(Bundle savedInstanceState) {


        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_home);

        dateFormatter = new SimpleDateFormat("dd/MM/yyyy", Locale.US);

        db = FirebaseFirestore.getInstance();
        firebaseAuth = FirebaseAuth.getInstance();

        transactionList = new ArrayList<>();

        tvDateResult = findViewById(R.id.tv_dateresult);
        btnKiri = findViewById(R.id.btnkiri);
        btnKanan = findViewById(R.id.btnkanan);
        ButtonAdd = findViewById(R.id.btnAdd);
        tvTotalPemasukan = findViewById(R.id.TotalPemasukan);
        tvTotalPengeluaran = findViewById(R.id.TotalPengeluaran);


        recyclerView = findViewById(R.id.recyclerViewTransactions);
        recyclerView.setHasFixedSize(true);
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        adapter = new TransactionAdapter(this, transactionList);
        recyclerView.setAdapter(adapter);
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        TextView textViewHarian = findViewById(R.id.harian);
        TextView textViewMingguan = findViewById(R.id.mingguan);
        TextView textViewBulanan = findViewById(R.id.bulanan);
        TextView textViewTahunan = findViewById(R.id.tahunan);
        transactionList = new ArrayList<>();
        adapter = new TransactionAdapter(this, transactionList);
        recyclerView.setAdapter(adapter);

        loggedInUserName = firebaseAuth.getCurrentUser().getEmail();

        fetchDataFromFirestore();
        calculateTotal();

        ImageView menuImageView = findViewById(R.id.menu);
        menuImageView.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                PopupMenuHelper.menu(v, Home.this);
            }
        });

        textViewTahunan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                // Ketika TextView "tahunan" ditekan, panggil method untuk mengambil data transaksi tahunan
                fetchDataYearlyFromFirestore();
            }
        });

        textViewBulanan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                // Ketika TextView "bulanan" ditekan, panggil method untuk mengambil data transaksi bulanan
                fetchDataMonthlyFromFirestore();
            }
        });

        textViewMingguan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                // Ketika TextView "mingguan" ditekan, panggil method untuk mengambil data transaksi mingguan
                fetchDataWeeklyFromFirestore();
            }
        });

        textViewHarian.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                // Pastikan adapter diganti kembali ke TransactionAdapter
                recyclerView.setAdapter(adapter);
                fetchDataFromFirestore();
            }
        });


        ButtonAdd.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                startActivity(new Intent(Home.this, Pencatatan.class));
            }
        });
        btnKiri.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                // Ambil tanggal yang ditampilkan
                String currentDateString = tvDateResult.getText().toString();
                // Ubah ke format Calendar
                Calendar currentCalendar = Calendar.getInstance();
                try {
                    currentCalendar.setTime(dateFormatter.parse(currentDateString));
                } catch (Exception e) {
                    e.printStackTrace();
                }
                // Kurangi satu hari
                currentCalendar.add(Calendar.DAY_OF_MONTH, -1);
                // Update TextView dengan tanggal baru
                String newDateString = dateFormatter.format(currentCalendar.getTime());
                tvDateResult.setText(newDateString);
                // Ambil data dari Firestore untuk tanggal baru
                fetchDataFromFirestoreByDate(newDateString);
            }
        });
        btnKanan.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                // Ambil tanggal yang ditampilkan
                String currentDateString = tvDateResult.getText().toString();
                // Ubah ke format Calendar
                Calendar currentCalendar = Calendar.getInstance();
                try {
                    currentCalendar.setTime(dateFormatter.parse(currentDateString));
                } catch (Exception e) {
                    e.printStackTrace();
                }
                // Tambah satu hari
                currentCalendar.add(Calendar.DAY_OF_MONTH, 1);
                // Update TextView dengan tanggal baru
                String newDateString = dateFormatter.format(currentCalendar.getTime());
                tvDateResult.setText(newDateString);
                // Ambil data dari Firestore untuk tanggal baru
                fetchDataFromFirestoreByDate(newDateString);
            }
        });


        tvDateResult.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                showDateDialog();
            }
        });

    }

    // Assuming you fetch or update data somewhere in Home
    // Correctly setting new data to adapter
    public void updateData(List<Transaction> newTransactions) {
        adapter.setTransactions(newTransactions);
        calculateTotal();  // Ensure totals are recalculated
    }


    public TransactionAdapter getTransactionAdapter() {
        return this.adapter;
    }

    public void showBottomSheet(View view) {
        MyBottomSheetDialogFragment bottomSheetDialogFragment = new MyBottomSheetDialogFragment();
        bottomSheetDialogFragment.show(getSupportFragmentManager(), bottomSheetDialogFragment.getTag());
    }

    private void changeDateBy(int days) {
        String currentDateString = tvDateResult.getText().toString();
        Calendar currentCalendar = Calendar.getInstance();
        try {
            currentCalendar.setTime(dateFormatter.parse(currentDateString));
        } catch (Exception e) {
            e.printStackTrace();
        }
        currentCalendar.add(Calendar.DAY_OF_MONTH, days);
        String newDateString = dateFormatter.format(currentCalendar.getTime());
        tvDateResult.setText(newDateString);
        fetchDataFromFirestoreByDate(newDateString);
    }

    private void showDateDialog() {
        Calendar newCalendar = Calendar.getInstance();
        datePickerDialog = new DatePickerDialog(this, new DatePickerDialog.OnDateSetListener() {

            @Override
            public void onDateSet(DatePicker view, int year, int monthOfYear, int dayOfMonth) {
                Calendar newDate = Calendar.getInstance();
                newDate.set(year, monthOfYear, dayOfMonth);
                String selectedDate = dateFormatter.format(newDate.getTime());
                tvDateResult.setText(selectedDate);
                fetchDataFromFirestoreByDate(selectedDate);
            }

        }, newCalendar.get(Calendar.YEAR), newCalendar.get(Calendar.MONTH), newCalendar.get(Calendar.DAY_OF_MONTH));

        datePickerDialog.show();
    }
}
