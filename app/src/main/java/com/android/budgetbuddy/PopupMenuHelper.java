package com.android.budgetbuddy;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.style.ImageSpan;
import android.view.MenuItem;
import android.view.View;
import android.widget.PopupMenu;
import android.widget.Toast;
import android.app.AlertDialog;
import android.content.DialogInterface;
import androidx.core.graphics.drawable.DrawableCompat;
import com.google.firebase.auth.FirebaseAuth;


public class PopupMenuHelper {

    public static void menu(View view, Context context) {
        PopupMenu popupMenu = new PopupMenu(context, view);
        popupMenu.getMenuInflater().inflate(R.menu.popup_menu, popupMenu.getMenu());

        for (int i = 0; i < popupMenu.getMenu().size(); i++) {
            MenuItem menuItem = popupMenu.getMenu().getItem(i);
            SpannableStringBuilder builder = new SpannableStringBuilder("   " + menuItem.getTitle());

            Drawable icon = menuItem.getIcon();
            if (icon != null) {
                icon.setBounds(0, 0, (int) (40 * context.getResources().getDisplayMetrics().density), (int) (40 * context.getResources().getDisplayMetrics().density));
                icon = DrawableCompat.wrap(icon);
                DrawableCompat.setTint(icon.mutate(), Color.BLACK);
                builder.setSpan(new ImageSpan(icon), 0, 1, Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
                menuItem.setTitle(builder);
            }
        }

        popupMenu.setOnMenuItemClickListener(new PopupMenu.OnMenuItemClickListener() {
            @Override
            public boolean onMenuItemClick(MenuItem item) {
                if (item.getItemId() == R.id.menu_profil) {
                    Toast.makeText(context, "Profil clicked!", Toast.LENGTH_SHORT).show();
                    return true;
                } else if (item.getItemId() == R.id.menu_pengaturan) {
                    Toast.makeText(context, "Pengaturan clicked!", Toast.LENGTH_SHORT).show();
                    return true;
                } else if (item.getItemId() == R.id.menu_logout) {
                    // Membuat AlertDialog untuk konfirmasi logout
                    AlertDialog.Builder builder = new AlertDialog.Builder(context);
                    builder.setTitle("Konfirmasi Log Out");
                    builder.setMessage("Apakah Anda yakin ingin log out?");

                    // Menambahkan tombol "Ya" untuk melanjutkan proses log out
                    builder.setPositiveButton("Ya", new DialogInterface.OnClickListener() {
                        @Override
                        public void onClick(DialogInterface dialog, int which) {
                            SharedPreferences preferences = context.getSharedPreferences("BudgetBuddyPrefs", Context.MODE_PRIVATE);
                            SharedPreferences.Editor editor = preferences.edit();
                            editor.clear();
                            editor.apply();
                            FirebaseAuth.getInstance().signOut();
                            Intent intent = new Intent(context, Login.class);
                            context.startActivity(intent);
                        }
                    });

                    // Menambahkan tombol "Tidak" untuk membatalkan proses log out
                    builder.setNegativeButton("Tidak", new DialogInterface.OnClickListener() {
                        @Override
                        public void onClick(DialogInterface dialog, int which) {
                            dialog.dismiss();
                        }
                    });

                    // Menampilkan AlertDialog
                    AlertDialog dialog = builder.create();
                    dialog.show();
                    return true;
                } else {
                    return false;
                }
            }
        });

        popupMenu.show();
    }
}
