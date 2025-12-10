# BAB III
# ANALISIS DAN PERANCANGAN SISTEM

 3.1 Analisis Kebutuhan Sistem

 3.1.1 Analisis Kebutuhan Fungsional

Kebutuhan fungsional adalah kebutuhan yang berkaitan dengan fungsi-fungsi yang harus ada dalam sistem. Aplikasi Inventaris Barang ini memiliki beberapa kebutuhan fungsional utama yaitu:

Pertama, sistem harus menyediakan fitur autentikasi berupa login untuk mengamankan akses ke aplikasi. Kedua, sistem harus dapat menampilkan dashboard yang berisi ringkasan informasi inventaris. Ketiga, sistem harus mampu mengelola data barang dengan operasi CRUD (Create, Read, Update, Delete) yang lengkap. Keempat, sistem harus menyediakan fitur pencarian dan filter untuk memudahkan pengguna menemukan data barang tertentu. Kelima, sistem harus dapat mengekspor data inventaris ke format Excel untuk keperluan pelaporan. Keenam, sistem harus melakukan validasi input untuk memastikan data yang dimasukkan valid dan konsisten. Terakhir, sistem harus memberikan notifikasi atau feedback kepada pengguna untuk setiap aksi yang dilakukan.

 3.1.2 Analisis Kebutuhan Non-Fungsional

Kebutuhan non-fungsional berkaitan dengan karakteristik dan kualitas sistem. Aplikasi ini dirancang dengan mempertimbangkan beberapa aspek penting:

Dari segi usability, aplikasi harus mudah digunakan dengan interface yang intuitif dan user-friendly sehingga pengguna dapat dengan cepat memahami cara penggunaan tanpa training khusus. Dari segi performance, aplikasi harus responsif dengan waktu loading yang cepat untuk setiap operasi, idealnya tidak lebih dari 3 detik. Dari segi reliability, aplikasi harus stabil dan dapat berjalan dengan baik tanpa error yang sering terjadi. Dari segi security, data aplikasi harus aman dengan sistem autentikasi yang memadai. Dari segi compatibility, aplikasi harus dapat berjalan dengan baik di platform Android dan iOS. Dari segi maintainability, struktur code harus rapi dan mudah untuk di-maintenance di masa depan. Terakhir, aplikasi harus responsive dan dapat beradaptasi dengan berbagai ukuran layar device.

3.2 Perancangan Alur Sistem

3.2.1 Alur Proses Login

Proses login dimulai ketika user membuka aplikasi dan akan diarahkan ke halaman login. User kemudian memasukkan username dan password pada form yang tersedia. Sistem akan melakukan validasi input untuk memastikan tidak ada field yang kosong. Setelah itu, sistem melakukan verifikasi kredensial dengan data yang tersimpan di database. Jika kredensial valid, sistem akan menyimpan session user dan mengarahkan user ke halaman dashboard. Namun jika kredensial tidak valid, sistem akan menampilkan pesan error yang memberi tahu bahwa username atau password salah, dan user diminta untuk memasukkan kredensial kembali.

3.2.2 Alur Proses Kelola Data Barang

Untuk menambah data barang, user membuka halaman list barang dan menekan tombol tambah. Sistem akan menampilkan form input dengan berbagai field seperti kode barang, nama barang, kategori, jumlah, satuan, kondisi, lokasi, tanggal masuk, harga, dan keterangan. User mengisi data yang diperlukan kemudian menekan tombol simpan. Sistem melakukan validasi untuk memastikan semua field required terisi dengan benar dan kode barang bersifat unik. Jika validasi berhasil, data akan disimpan ke database dan sistem menampilkan notifikasi sukses. Jika validasi gagal, sistem menampilkan pesan error yang sesuai.

Untuk mengedit data barang, user dapat membuka halaman detail barang atau langsung menekan icon edit pada list. Sistem akan menampilkan form edit yang sudah terisi dengan data existing. User dapat mengubah data yang diinginkan kemudian menekan tombol simpan. Sistem melakukan validasi yang sama seperti saat tambah data. Jika valid, data akan diupdate di database dan ditampilkan notifikasi sukses.

Untuk menghapus data barang, user menekan icon delete pada list atau memilih menu delete di halaman detail. Sistem akan menampilkan dialog konfirmasi untuk memastikan user benar-benar ingin menghapus data. Jika user mengkonfirmasi, data akan dihapus dari database dan sistem menampilkan notifikasi bahwa data berhasil dihapus. Jika user membatalkan, dialog akan ditutup tanpa perubahan data.

Untuk melihat detail barang, user cukup menekan salah satu item barang pada list. Sistem akan mengambil data lengkap dari database dan menampilkannya dalam halaman detail yang terstruktur dengan baik, menampilkan semua informasi barang secara lengkap.

3.2.3 Alur Proses Pencarian dan Filter

User dapat melakukan pencarian barang dengan mengetikkan keyword pada search bar yang tersedia di halaman list. Sistem akan mencari data barang berdasarkan nama atau kode yang sesuai dengan keyword. Selain itu, user juga dapat memfilter data berdasarkan kategori dengan memilih kategori dari dropdown filter. Sistem akan menampilkan hasil pencarian atau filter pada list. Jika tidak ada data yang sesuai, sistem akan menampilkan pesan bahwa data tidak ditemukan. User dapat menghapus filter kapan saja untuk melihat kembali semua data.

3.2.4 Alur Proses Export ke Excel

Proses export dimulai ketika user menekan tombol Export to Excel pada halaman list barang. Sistem akan menampilkan loading indicator dan mulai mengambil semua data barang dari database. Sistem kemudian membuat file Excel dengan format yang rapi, meliputi header kolom yang dibold dan data-data barang yang tersusun dalam rows. Nama file akan digenerate otomatis dengan format yang menyertakan tanggal dan waktu. Untuk platform web, file akan otomatis terdownload melalui browser. Untuk platform mobile, file akan disimpan ke folder Downloads atau ditampilkan dialog share. Setelah proses selesai, sistem menampilkan notifikasi sukses dan menghilangkan loading indicator.

3.3 Perancangan Database

3.3.1 Struktur Database

Aplikasi ini menggunakan database relational yang dapat berupa SQLite untuk penyimpanan lokal di mobile atau Firebase/Cloud Storage jika menggunakan cloud. Database terdiri dari dua tabel utama yaitu tabel Users untuk menyimpan data pengguna dan tabel Barang untuk menyimpan data inventaris.
 3.3.2 Tabel Users

Tabel Users menyimpan informasi pengguna aplikasi dengan field-field sebagai berikut: id sebagai primary key yang auto increment, username dengan tipe varchar maksimal 50 karakter yang bersifat unique dan not null, password dengan tipe varchar maksimal 255 karakter untuk menyimpan password terenkripsi, nama_lengkap dengan tipe varchar maksimal 100 karakter untuk menyimpan nama lengkap user, dan created_at dengan tipe datetime untuk mencatat kapan data dibuat dengan default value current timestamp.

### 3.3.3 Tabel Barang

Tabel Barang menyimpan data inventaris barang dengan struktur yang lebih kompleks. Field id sebagai primary key yang auto increment untuk identifier unik setiap barang. Field kode_barang bertipe varchar maksimal 50 karakter yang bersifat unique dan not null untuk kode unik barang. Field nama_barang bertipe varchar maksimal 100 karakter yang not null untuk nama barang. Field kategori bertipe varchar maksimal 50 karakter yang not null untuk menyimpan kategori barang seperti Elektronik, Furniture, ATK, dan lainnya.

Field jumlah bertipe integer yang not null dengan default value 0 untuk menyimpan jumlah stok barang. Field satuan bertipe varchar maksimal 20 karakter yang not null untuk menyimpan satuan seperti Pcs, Unit, Set, Lusin, dan lainnya. Field kondisi bertipe varchar maksimal 20 karakter yang not null untuk menyimpan kondisi barang seperti Baik, Rusak Ringan, atau Rusak Berat. Field lokasi bertipe varchar maksimal 100 karakter yang nullable untuk menyimpan lokasi penyimpanan barang. Field tanggal_masuk bertipe date yang not null untuk mencatat tanggal barang masuk inventaris.

Field harga bertipe decimal dengan precision 15 dan scale 2 yang nullable untuk menyimpan harga barang. Field keterangan bertipe text yang nullable untuk menyimpan catatan atau keterangan tambahan. Field created_at bertipe datetime dengan default current timestamp untuk mencatat kapan record dibuat. Field updated_at bertipe datetime dengan default current timestamp untuk mencatat kapan terakhir kali record diupdate.

### 3.3.4 Relasi Antar Tabel

Dalam desain database ini, tabel Users dan tabel Barang tidak memiliki relasi foreign key secara langsung. Setiap tabel bersifat independen untuk memudahkan maintenance dan pengembangan. Namun jika di masa depan diperlukan tracking user yang menginput atau mengupdate data, dapat ditambahkan field created_by dan updated_by pada tabel Barang yang mereferensi ke id pada tabel Users.

## 3.4 Perancangan Antarmuka Pengguna

### 3.4.1 Halaman Splash Screen

Splash Screen adalah halaman pertama yang muncul saat aplikasi dibuka. Halaman ini menampilkan logo aplikasi di tengah layar, nama aplikasi "Inventaris App", dan loading indicator. Halaman ini akan ditampilkan selama 2-3 detik sebelum otomatis berpindah ke halaman login.

### 3.4.2 Halaman Login

Halaman login berfungsi sebagai gerbang autentikasi untuk masuk ke aplikasi. Halaman ini menampilkan logo aplikasi di bagian atas, diikuti dengan dua text field yaitu username dan password. Text field username dilengkapi dengan icon person, sedangkan text field password dilengkapi dengan icon lock dan tombol show/hide password untuk keamanan. Di bagian bawah terdapat button Login dengan warna primary yang memenuhi lebar layar. Sistem akan melakukan validasi untuk memastikan username dan password tidak boleh kosong sebelum proses autentikasi dilakukan.

### 3.4.3 Halaman Dashboard

Dashboard adalah halaman utama yang muncul setelah user berhasil login. Halaman ini menampilkan AppBar dengan judul Dashboard dan menu logout. Bagian konten utama menampilkan summary cards yang memberikan ringkasan informasi seperti total barang, total kategori, dan informasi lain yang relevan. Di bawahnya terdapat menu-menu utama dalam bentuk card yang mengarahkan ke fitur-fitur utama seperti Data Inventaris, Tambah Barang, dan Laporan. Terdapat juga FloatingActionButton di pojok kanan bawah untuk quick access menambah barang baru.

### 3.4.4 Halaman List Inventaris

Halaman ini menampilkan daftar semua barang inventaris dalam bentuk list yang terorganisir. Di bagian atas terdapat AppBar dengan judul Data Inventaris dan icon search. Tepat di bawahnya tersedia search bar untuk melakukan pencarian dan dropdown filter untuk memfilter berdasarkan kategori. Setiap item barang ditampilkan dalam bentuk card yang menunjukkan informasi utama seperti kode barang, nama barang, kategori dengan color badge, serta jumlah dan satuan. Setiap card dilengkapi dengan icon edit dan delete untuk akses cepat. Di bagian bawah atau menu terdapat button Export to Excel. Halaman ini juga mendukung pull to refresh dan pagination jika data banyak. FloatingActionButton dengan icon plus tersedia untuk menambah barang baru.

### 3.4.5 Halaman Form Tambah/Edit Barang

Halaman form digunakan baik untuk menambah barang baru maupun mengedit barang existing. AppBar menampilkan judul yang berbeda sesuai mode (Tambah Barang atau Edit Barang) dengan tombol back. Form berada dalam ScrollView untuk mengakomodasi semua field. Field-field yang tersedia meliputi Kode Barang, Nama Barang, Kategori (dropdown), Jumlah, Satuan (dropdown), Kondisi (dropdown), Lokasi, Tanggal Masuk (dengan DatePicker), Harga (dengan format currency), dan Keterangan (multiline text area).

Setiap field yang required akan ditandai dengan asterisk dan dilengkapi dengan validasi real-time yang menampilkan error message di bawah field jika input tidak valid. Di bagian bawah form terdapat dua button yaitu Simpan dengan warna primary dan Batal dengan style outlined. Button Simpan akan menyimpan data setelah semua validasi berhasil, sedangkan button Batal akan membatalkan operasi dan kembali ke halaman sebelumnya.

### 3.4.6 Halaman Detail Barang

Halaman detail menampilkan informasi lengkap dari satu barang dalam format yang mudah dibaca. AppBar menampilkan judul Detail Barang dengan tombol back dan menu yang berisi opsi Edit dan Delete. Konten utama berupa card atau container dengan layout vertical yang tersusun rapi. Di bagian header ditampilkan kode dan nama barang dengan ukuran text yang besar untuk penekanan.

Informasi barang dikelompokkan menjadi beberapa section yang dipisahkan dengan divider. Section informasi utama menampilkan kategori dengan color badge, jumlah dengan satuan, dan kondisi dengan color indicator. Section informasi tambahan menampilkan lokasi, tanggal masuk dengan format DD/MM/YYYY, dan harga dengan format rupiah. Jika ada keterangan, ditampilkan di section terpisah. Di bagian bawah terdapat metadata yang menunjukkan kapan data dibuat dan terakhir diupdate. Button Edit dan Hapus tersedia di bagian bawah untuk melakukan aksi lanjutan.

### 3.4.7 Desain Visual

Aplikasi menggunakan skema warna Material Design dengan warna primary biru yang memberikan kesan profesional dan modern. Warna secondary orange digunakan untuk accent dan highlight. Background utama menggunakan warna putih dengan surface abu-abu muda untuk card dan container, memberikan kontras yang baik dan nyaman di mata. Warna merah digunakan untuk error state dan aksi delete, hijau untuk success message, dan orange untuk warning.

Typography menggunakan font family Roboto yang merupakan default Material Design. Ukuran font disesuaikan dengan hierarki informasi, dari headline berukuran besar untuk judul utama hingga caption berukuran kecil untuk metadata. Spacing dan layout mengikuti standar Material Design dengan padding 16dp untuk padding umum dan margin yang konsisten antar elemen.

## 3.5 Perancangan Navigasi

Aplikasi menggunakan navigasi hierarki yang intuitif. Alur navigasi dimulai dari Splash Screen yang otomatis berpindah ke halaman Login. Setelah login berhasil, user masuk ke Dashboard sebagai halaman pusat. Dari Dashboard, user dapat navigasi ke List Inventaris yang menjadi halaman utama untuk melihat semua data barang.

Dari List Inventaris, user dapat membuka Detail Barang dengan menekan salah satu item. Dari Detail Barang, user dapat melakukan Edit atau Delete. User juga dapat langsung menambah barang baru dari List Inventaris atau Dashboard menggunakan FloatingActionButton. Setiap halaman dilengkapi dengan back button di AppBar untuk kembali ke halaman sebelumnya, dan Android back button juga didukung. User dapat logout dari Dashboard yang akan mengembalikan ke halaman Login.

## 3.6 Perancangan Fitur Export Excel

Fitur export Excel dirancang untuk menghasilkan file dengan format yang rapi dan profesional. File akan diberi nama otomatis dengan format Inventaris diikuti tanggal dan waktu pembuatan untuk memudahkan identifikasi. File Excel berisi satu sheet bernama Data Inventaris dengan struktur yang jelas.

Baris pertama adalah header dengan background biru, font putih dan bold, serta alignment center. Header berisi nama-nama kolom seperti No, Kode Barang, Nama Barang, Kategori, Jumlah, Satuan, Kondisi, Lokasi, Tanggal Masuk, Harga, dan Keterangan. Baris-baris selanjutnya berisi data barang dengan alignment yang disesuaikan: left untuk text, right untuk number, dan center untuk date. Setiap cell diberi border dan menggunakan alternating row colors (putih dan abu-abu muda) untuk memudahkan pembacaan.

Implementasi download disesuaikan dengan platform. Untuk web, file otomatis terdownload melalui browser menggunakan Blob dan AnchorElement. Untuk mobile, file disimpan ke folder Downloads setelah mendapatkan permission yang diperlukan, atau ditampilkan dialog share untuk berbagi file. Package yang digunakan meliputi excel untuk generate file, path_provider untuk mendapatkan directory path, permission_handler untuk request permission, dan dart:html untuk implementasi web.

## 3.7 Perancangan Validasi dan Keamanan

Validasi input dilakukan di berbagai level untuk memastikan integritas data. Pada form login, username dan password tidak boleh kosong dengan panjang minimal yang ditentukan. Pada form barang, kode barang harus unik dan alphanumeric, nama barang harus diisi dengan panjang minimal, kategori dan satuan harus dipilih dari dropdown, jumlah harus berupa integer positif, tanggal masuk harus valid dan tidak boleh tanggal masa depan, serta harga jika diisi harus berupa decimal positif.

Error handling dirancang untuk memberikan feedback yang jelas kepada user. Database error seperti connection error atau constraint violation akan ditampilkan dengan pesan yang user-friendly. Network error jika menggunakan cloud akan memberikan pesan sesuai kondisi seperti no internet, timeout, atau server error. Validation error akan menampilkan pesan spesifik untuk setiap jenis kesalahan input.

Keamanan data dijaga dengan beberapa measures. Password disimpan dalam bentuk terenkripsi menggunakan hashing algorithm. Session management menggunakan token untuk maintain login state. Auto logout diterapkan setelah periode inaktif tertentu. Input sanitization dilakukan untuk mencegah SQL injection. Secure storage digunakan untuk menyimpan credentials. Access control memastikan user hanya dapat mengakses aplikasi setelah login dengan valid.

