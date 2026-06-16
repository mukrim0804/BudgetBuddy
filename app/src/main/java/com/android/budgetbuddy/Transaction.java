package com.android.budgetbuddy;

public class Transaction {
    private String id;
    private String Catatan;
    private String Jenis;
    private String Kategori;
    private double Nominal;
    private String Tanggal;
    private String User;

    public String getCatatan() {
        return Catatan;

    }
    public String getId() {
        return id;
    }
    public void setId(String id) {
        this.id = id;
    }

    public String getJenis() {
        return Jenis;

    }

    public String getKategori() {
        return Kategori;
    }

    public double getNominal() {
        return Nominal;
    }

    public String getTanggal() {
        return Tanggal;
    }

    public String getUser() {
        return User;
    }
}
