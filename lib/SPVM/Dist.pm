package SPVM::Dist;

use strict;
use warnings;
use Carp 'confess';

use File::Copy 'copy', 'move';
use File::Path 'mkpath';
use File::Find 'find';
use File::Basename 'dirname', 'basename';
use SPVM::Builder::Util;
use SPVM::Builder::Config::Util;
use Getopt::Long 'GetOptions';
use Time::Piece();

# Field metods
sub force {
  my $self = shift;
  if (@_) {
    $self->{force} = $_[0];
    return $self;
  }
  else {
    return $self->{force};
  }
}

sub class_name {
  my $self = shift;
  if (@_) {
    $self->{class_name} = $_[0];
    return $self;
  }
  else {
    return $self->{class_name};
  }
}

sub output_dir {
  my $self = shift;
  if (@_) {
    $self->{output_dir} = $_[0];
    return $self;
  }
  else {
    return $self->{output_dir};
  }
}

sub native {
  my $self = shift;
  if (@_) {
    $self->{native} = $_[0];
    return $self;
  }
  else {
    return $self->{native};
  }
}

sub precompile {
  my $self = shift;
  if (@_) {
    $self->{precompile} = $_[0];
    return $self;
  }
  else {
    return $self->{precompile};
  }
}

sub resource {
  my $self = shift;
  if (@_) {
    $self->{resource} = $_[0];
    return $self;
  }
  else {
    return $self->{resource};
  }
}

sub interface {
  my $self = shift;
  if (@_) {
    $self->{interface} = $_[0];
    return $self;
  }
  else {
    return $self->{interface};
  }
}

sub only_lib_files {
  my $self = shift;
  if (@_) {
    $self->{only_lib_files} = $_[0];
    return $self;
  }
  else {
    return $self->{only_lib_files};
  }
}

sub no_pm_file {
  my $self = shift;
  if (@_) {
    $self->{no_pm_file} = $_[0];
    return $self;
  }
  else {
    return $self->{no_pm_file};
  }
}

sub lib_dir {
  my $self = shift;
  if (@_) {
    $self->{lib_dir} = $_[0];
    return $self;
  }
  else {
    return $self->{lib_dir};
  }
}

sub user_name {
  my $self = shift;
  if (@_) {
    $self->{user_name} = $_[0];
    return $self;
  }
  else {
    return $self->{user_name};
  }
}

sub user_email {
  my $self = shift;
  if (@_) {
    $self->{user_email} = $_[0];
    return $self;
  }
  else {
    return $self->{user_email};
  }
}

sub version_from {
  my $self = shift;
  if (@_) {
    $self->{version_from} = $_[0];
    return $self;
  }
  else {
    return $self->{version_from};
  }
}

# Class methods
sub new {
  my $class = shift;
  
  my $self = {@_};
  
  bless $self, $class;

  my $class_name = $self->class_name;
  unless (defined $self->class_name) {
    confess("A class name must be specified");
  }
  
  if (defined $self->output_dir) {
    # Remove tailing / or \
    my $output_dir = $self->output_dir;
    $output_dir =~ s|[/\\]$||;
    $self->output_dir($output_dir);
  }
  else {
    my $default_output_dir = "SPVM::$class_name";
    $default_output_dir =~ s/::/-/g;
    $self->output_dir($default_output_dir);
  }
  
  my $native = $self->native;
  if (defined $native && !($native eq 'c' || $native eq 'c++')) {
    confess("Can't support native \"$native\"");
  }
  
  my $resource = $self->resource;
  if ($resource && !defined $native) {
    $self->native('c');
  }
  
  return $self;
}

# Instance methods
sub create_path {
  my ($self, $file_base_name) = @_;
  
  my $output_dir = $self->output_dir;
  
  my $path;
  if (defined $output_dir) {
    $path = "$output_dir/$file_base_name";
  }
  else {
    $path = $file_base_name;
  }
  
  return $path;
}

sub create_lib_rel_file {
  my ($self, $file_base_name) = @_;
  
  my $lib_rel_file;
  
  my $only_lib_files = $self->only_lib_files;
  if ($only_lib_files) {
    $lib_rel_file = $file_base_name;
  }
  else {
    $lib_rel_file = "lib/$file_base_name";
  }
  
  return $lib_rel_file;
}

sub generate_file {
  my ($self, $rel_file, $content) = @_;
  
  my $file = $self->create_path($rel_file);
  my $dir = dirname $file;
  
  $self->generate_dir($dir);
  
  my $force = $self->force;
  if ($force || !-f $file) {
    print "  [write]$file\n";
    SPVM::Builder::Util::spurt_binary($file, $content);
  }
  else {
    print "  [exists]$file\n";
  }
}

sub generate_dir {
  my ($self, $rel_dir) = @_;
  
  my @created = mkpath $rel_dir;
  if (@created) {
    print "  [mkdir]$rel_dir\n";
  }
}

sub generate_spvm_class_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # User name
  my $user_name = $self->user_name;
  unless (defined $user_name) {
    $user_name = '[--user-name]'
  }
  
  # Year
  my $year = $self->_year;

  my $interface = $self->interface;
  
  my $attributes = "";
  if ($interface) {
    $attributes = ": interface_t ";
  }

  my $version_decl = 'version "0.001";';
  
  my $only_lib_files = $self->only_lib_files;
  if ($only_lib_files) {
    $version_decl = '';
  }
  
  my $version_from = $self->{version_from};
  my $version_from_decl = '';
  if (length $version_from) {
    $version_from_decl = "version_from $version_from;";
  }
  
  my $precompile_attribute_part = $self->precompile ? 'precompile ' : '';
  
  my $spvm_class_content = <<"EOS";
# Copyright (c) $year $user_name
# MIT License

class $class_name ${attributes}{
  $version_decl$version_from_decl
  
  ${precompile_attribute_part}static method my_method : void () {
    
  }
}
EOS
  
  # Generate file
  my $spvm_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'spvm');
  my $lib_dir = $self->lib_dir;
  $spvm_class_rel_file = $self->create_lib_rel_file($spvm_class_rel_file);
  $self->generate_file($spvm_class_rel_file, $spvm_class_content);
}

sub generate_perl_class_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # Year
  my $year = $self->_year;
  
  # User name
  my $user_name = $self->user_name;
  unless (defined $user_name) {
    $user_name = '[--user-name]'
  }
  
  # User email
  my $user_email = $self->user_email;
  unless (defined $user_email) {
    $user_email = '[--user-email]'
  }

  my $interface = $self->interface;
  my $resource = $self->resource;
  
  # Description
  my $description;
  my $main_doc;
  if ($interface) {
    $description = "$class_name interface in L<SPVM> has interface methods to do someting.";
    $main_doc  = <<"EOS";
=head1 Usage

  interface $class_name;

=head1 Details



=head1 Interface Methods



EOS
  }
  elsif ($resource) {
    $description = "$class_name class in L<SPVM> is a L<resource|SPVM::Document::Resource> class for something.";
    
    my $native = $self->native;
    my $new_method;
    if ($native eq 'c') {
      $new_method = 'new_c99';
    }
    elsif ($native eq 'c++') {
      $new_method = 'new_cpp';
    }
    
    my $native_module_ext;
    if (defined $native) {
      if ($native eq 'c') {
        $native_module_ext = 'c';
      }
      elsif ($native eq 'c++') {
        $native_module_ext = 'cpp';
      }
    }
    
    # extern C for C++
    my $extern_c_start;
    my $extern_c_end;
    if ($native eq 'c++') {
      $extern_c_start = qq(extern "C" {);
      $extern_c_end = "}";
    }
    else {
      $extern_c_start = '';
      $extern_c_end = '';
    }
    
    my $config_ext = SPVM::Builder::Config::Util::get_config_ext();
    
    $main_doc  = <<"EOS";
=head1 Usage

MyClass.$config_ext:
  
  my \$config = SPVM::Builder::Config->$new_method;
  
  \$config->use_resource('$class_name');
  
  \$config;

MyClass.$native_module_ext:

  #include "spvm_native.h"
  #include "foo.h"
  
  $extern_c_start
  
  int32_t SPVM__MyClass__test(SPVM_ENV* env, SPVM_VALUE* stack) {
    
    // Use functions in foo.h
    
    return 0;
  }
  
  $extern_c_end
  
=head1 Details



=head1 Original Product



=head1 Original Product Version



=head1 Language



=head1 Language Standard



=head1 Required Libraries



=head1 Required Linker Flags



=head1 Required Resources



=head1 Header Files



=head1 Source Files



=head1 Compiler Flags



=head1 How to Create Resource



=head2 Donwload



=head2 Extracting Source Files



=head2 Extracting Header Files



EOS
  }
  else {
    $description = "$class_name class in L<SPVM> has methods to do someting.";
    $main_doc  = <<"EOS";
=head1 Usage

  use $class_name;

=head1 Details



=head1 Super Class



=head1 Interfaces



=head1 Enumerations



=head1 Fields



=head1 Class Methods



=head1 Instance Methods



=head1 Well Known Child Classes



=head1 See Also



EOS
  }
  
  my $version_decl = 'our $VERSION = "0.001";';
  
  my $only_lib_files = $self->only_lib_files;
  if ($only_lib_files) {
    $version_decl = '';
  }
  
  # Content
  my $perl_class_content = "";
  $perl_class_content = <<"EOS";
package SPVM::$class_name;

$version_decl

1;

=encoding utf8

=head1 Name

SPVM::$class_name - Short Description

=head1 Description

$description

$main_doc
=head1 Repository



=head1 Author

$user_name C<$user_email>

=head1 Copyright & License

Copyright (c) $year $user_name

MIT License

EOS

  # Generate file
  my $perl_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'pm');
  $perl_class_rel_file =  $self->create_lib_rel_file($perl_class_rel_file);
  $self->generate_file($perl_class_rel_file, $perl_class_content);
}

sub generate_native_config_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # C or C++
  my $native = $self->native;
  my $new_method;
  if ($native eq 'c') {
    $new_method = 'new_c99';
  }
  elsif ($native eq 'c++') {
    $new_method = 'new_cpp';
  }
  
  # User name
  my $user_name = $self->user_name;
  unless (defined $user_name) {
    $user_name = '[--user-name]'
  }
  
  # Year
  my $year = $self->_year;
  
  my $is_resource = $self->{resource};
  my $is_resource_code = '';
  if ($is_resource) {
    $is_resource_code = '$config->is_resource(1);';
  }
  
  # Content
  my $native_config_content = <<"EOS";
# Copyright (c) $year $user_name
# MIT License

my \$config = SPVM::Builder::Config->$new_method;

$is_resource_code

\$config;
EOS

  # Generate file
  my $config_ext = SPVM::Builder::Config::Util::get_config_ext();
  my $native_config_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, $config_ext);
  $native_config_rel_file =  $self->create_lib_rel_file($native_config_rel_file);
  $self->generate_file($native_config_rel_file, $native_config_content);
}

sub generate_native_class_file {
  my ($self) = @_;

  my $class_name = $self->class_name;
  
  # extern C for C++
  my $native = $self->native;
  my $extern_c_start;
  my $extern_c_end;
  if ($native eq 'c++') {
    $extern_c_start = qq(extern "C" {);
    $extern_c_end = "}";
  }
  else {
    $extern_c_start = '';
    $extern_c_end = '';
  }

  # Generate file
  my $native_module_ext;
  if (defined $native) {
    if ($native eq 'c') {
      $native_module_ext = 'c';
    }
    elsif ($native eq 'c++') {
      $native_module_ext = 'cpp';
    }
  }
  
  # Content
  my $native_class_name = $class_name;
  $native_class_name =~ s/::/__/g;
  my $native_class_file = $class_name;
  $native_class_file =~ s/::/\//g;
  $native_class_file .= ".$native_module_ext";

  # User name
  my $user_name = $self->user_name;
  unless (defined $user_name) {
    $user_name = '[--user-name]'
  }
  
  # Year
  my $year = $self->_year;
  
  my $native_class_content = <<"EOS";
// Copyright (c) $year $user_name
// MIT License

#include "spvm_native.h"

$extern_c_start

static const char* FILE_NAME = "$native_class_file";

int32_t SPVM__${native_class_name}__foo(SPVM_ENV* env, SPVM_VALUE* stack) {
  
  return 0;
}

$extern_c_end
EOS
  
  my $native_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, $native_module_ext);
  $native_class_rel_file =  $self->create_lib_rel_file($native_class_rel_file);
  $self->generate_file($native_class_rel_file, $native_class_content);
}

sub generate_gitkeep_file_for_native_module_include_dir {
  my ($self) = @_;

  my $class_name = $self->class_name;
  
  # Generate file
  my $gitkeep_rel_file_for_native_module_include_dir = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'native');
  $gitkeep_rel_file_for_native_module_include_dir .= '/include/.gitkeep';
  $gitkeep_rel_file_for_native_module_include_dir =  $self->create_lib_rel_file($gitkeep_rel_file_for_native_module_include_dir);
  $self->generate_file($gitkeep_rel_file_for_native_module_include_dir, '');
}

sub generate_gitkeep_file_for_native_module_src_dir {
  my ($self) = @_;

  my $class_name = $self->class_name;
  
  # Generate file
  my $gitkeep_rel_file_for_native_module_include_dir = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'native');
  $gitkeep_rel_file_for_native_module_include_dir .= '/src/.gitkeep';
  $gitkeep_rel_file_for_native_module_include_dir =  $self->create_lib_rel_file($gitkeep_rel_file_for_native_module_include_dir);
  $self->generate_file($gitkeep_rel_file_for_native_module_include_dir, '');
}

sub generate_gitignore_file {
  my ($self) = @_;
  
  my $gitignore_content = <<'EOS';
# ===============================================================
# Common
# ===============================================================

# Perl build
/blib/
/Makefile
*.old
*.bs
/MYMETA.yml
/MYMETA.json
/pm_to_blib
/_build/
/Build
/Build.bat
/Build.com

# C/C++
*.o
*.a
*.out
/core
/core.*

# Temp & archives
/SPVM-*
.spvm_build/
.tmp/
*.bak
*.BAK
*.tmp
*.swp
*~
*.log

# Version control
.git/

# ===============================================================
# OS specific
# ===============================================================

# Windows
*.def
*.obj
*.exe
*.dll
*.lib
*.exp
*.pdb
*.ilk
*.manifest
Thumbs.db
desktop.ini
$RECYCLE.BIN/

# macOS / iOS
*.dylib
.DS_Store
.AppleDouble
.LSOverride
._*

# Linux / Android / UNIX
*.so
.thumbnails/
.cache/
EOS
  
  # Generate file
  my $gitignore_rel_file = '.gitignore';
  $self->generate_file($gitignore_rel_file, $gitignore_content);
}

sub generate_gitattributes_file {
  my ($self) = @_;
  
  my $gitattributes_content = <<'EOS';
*.spvm text eol=lf
EOS
  
  # Generate file
  my $gitattributes_rel_file = '.gitattributes';
  $self->generate_file($gitattributes_rel_file, $gitattributes_content);
}

sub generate_manifest_skip_file {
  my ($self) = @_;
  
  # Content
  my $manifest_skip_content = <<'EOS';
# ===============================================================
# Common
# ===============================================================

# Perl build
^blib/
^Makefile$
\.old$
\.bs$
^MYMETA\.yml$
^MYMETA\.json$
^pm_to_blib$
^_build/
^Build$
^Build\.bat$
^Build\.com$

# C/C++
\.o$
\.a$
\.out$
^core\.
^core$

# Temp & archives
^SPVM-
\.spvm_build/
(^|/)\.tmp/
\.bak$
\.BAK$
\.tmp$
\.swp$
~$
\.log$

# Version control
(^|/)\.git/
(^|/)\.github/

# ===============================================================
# OS specific
# ===============================================================

# Windows
\.def$
\.obj$
\.exe$
\.dll$
\.lib$
\.exp$
\.pdb$
\.ilk$
\.manifest$
^Thumbs\.db$
^desktop\.ini$
^\$RECYCLE\.BIN/

# macOS / iOS
\.dylib$
(^|/)\.DS_Store$
^\.AppleDouble$
^\.LSOverride$
^\._

# Linux / Android / UNIX
\.so$
^\.thumbnails/
^\.cache/
EOS

  # Generate file
  my $manifest_skip_rel_file = 'MANIFEST.SKIP';
  $self->generate_file($manifest_skip_rel_file, $manifest_skip_content);
}

sub generate_changes_file {
  my ($self) = @_;

  # Year
  my $today_tp = Time::Piece::localtime;
  my $today = $today_tp->strftime('%Y-%m-%d');
  
  my $class_name = $self->class_name;
  
  # Content
  my $changes_content = <<"EOS";
Version history for SPVM::$class_name

0.001 $today

  [Changes]
    - First release.
  
EOS

  # Generate file
  my $changes_rel_file = 'Changes';
  $self->generate_file($changes_rel_file, $changes_content);
}


sub generate_readme_markdown_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # Content
  my $readme_markdown_content = <<"EOS";
# SPVM::$class_name

## Document

<a href="https://metacpan.org/pod/SPVM::$class_name">SPVM::$class_name - CPAN</a>

## See Also

<a href="https://github.com/yuki-kimoto/SPVM">SPVM - Github</a>

EOS
  
  # Generate file
  my $readme_markdown_rel_file = 'README.md';
  $self->generate_file($readme_markdown_rel_file, $readme_markdown_content);
}

sub generate_makefile_pl_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # Resource
  my $resource = $self->resource;
  
  # Make rule
  my $native_class_literal
    = $resource ? "'TestCase::$class_name'"
    : $self->native ? "'$class_name'" : '';
  my $precompile_class_literal = $self->precompile ? "'$class_name'" : '';
  my $make_rule_parallel
    = $resource ? "\$make_rule .= SPVM::Builder::Util::API::create_make_rule_parallel({%\$options, output_dir => \$test_class_search_dir, class_search_dir => [\$test_class_search_dir]});"
    : "\$make_rule .= SPVM::Builder::Util::API::create_make_rule_parallel(\$options);";
  my $perl_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'pm');
  $perl_class_rel_file =  $self->create_lib_rel_file($perl_class_rel_file);
  
  my $spvm_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'spvm');
  $spvm_class_rel_file =  $self->create_lib_rel_file($spvm_class_rel_file);
  
  # User name
  my $user_name = $self->user_name;
  unless (defined $user_name) {
    $user_name = '[--user-name]'
  }
  
  # User email
  my $user_email = $self->user_email;
  unless (defined $user_email) {
    $user_email = '[--user-email]'
  }
  
  my $config_ext = SPVM::Builder::Config::Util::get_config_ext();
  
  # "Makefile.PL" content
  my $makefile_pl_content = <<"END_OF_STRING";
use 5.020;
use ExtUtils::MakeMaker;
use strict;
use warnings;
use Config;
use Getopt::Long 'GetOptions';
use File::Path 'mkpath', 'rmtree';

GetOptions(
  'meta' => \\my \$meta,
  'no-build-spvm-modules' => \\my \$no_build_spvm_modules,
  'cc=s' => \\my \$cc,
  'ccflag=s' => \\my \@ccflags,
  'define=s' => \\my \@defines,
  'include-dir=s' => \\my \@include_dirs,
  'ld=s' => \\my \$ld,
  'ldflag=s' => \\my \@ldflags,
  'lib=s' => \\my \@libs,
  'lib-dir=s' => \\my \@lib_dirs,
  'debug' => \\my \$debug,
  'build-type=s' => \\my \$build_type,
  'asan-on-linux' => \\my \$asan_on_linux,
  'msvc' => \\my \$msvc,
  'parallel-make' => \\my \$parallel_make,
  'parallel-test' => \\my \$parallel_test,
  'jobs=i' => \\my \$jobs,
) or die 'Invalid command line options are specified.';

if (\$meta) {
  \$no_build_spvm_modules = 1;
}

my \$build_dir = '.spvm_build';
mkpath \$build_dir;

my \$config_global_file = '.spvm_build/global.$config_ext';
generate_config_global_file(\$config_global_file, {
  cc            => \$cc,
  ccflags       => \\\@ccflags,
  defines       => \\\@defines,
  include_dirs => \\\@include_dirs,
  ld            => \$ld,
  ldflags       => \\\@ldflags,
  libs => \\\@libs,
  lib_dirs => \\\@lib_dirs,
  debug         => \$debug,
  build_type    => \$build_type,
  asan_on_linux => \$asan_on_linux,
  msvc => \$msvc,
});

my \$asan_logs_dir = ".tmp/asan_logs";
if (\$asan_on_linux) {
  rmtree \$asan_logs_dir;
  mkpath \$asan_logs_dir;
}

unless (\$meta) {
  require SPVM::Builder::Util::API;
}

my \$gnu_make;
unless (\$meta) {
  \$gnu_make = SPVM::Builder::Util::API::search_gnu_make_command();
}

unless (\$meta) {
  unless (defined \$jobs) {
    my \$cpus = SPVM::Builder::Util::API::get_cpu_count();
    \$jobs = \$cpus + 2;
  }

  if (\$jobs > 16) {
    \$jobs = 16;
  }
}
\$jobs //= 1;

my \@test_clean_files = map { "t/" . join('', map { '*/' } 1 .. \$_) . "*.\$Config{so}" } (1 .. 10);
my \%configure_requires_and_prereq_pm = (
  'SPVM' => '$SPVM::VERSION',
);
WriteMakefile(
  NAME => 'SPVM::$class_name',
  VERSION_FROM => '$perl_class_rel_file',
  LICENSE => 'mit',
  (\$] >= 5.005 ?
    (ABSTRACT_FROM => '$perl_class_rel_file',
     AUTHOR => '$user_name<$user_email>') : ()),
  test => {TESTS => 't/*.t t/*/*.t t/*/*/*.t'},
  clean => {FILES => ['.spvm_build', \@test_clean_files]},
  META_MERGE => {
    'meta-spec' => {
      version => 2,
      # release_status => 'stable', # stable, testing, or unstable
    },
    resources => {
      repository => {
        type => 'git',
        url  => '',
        web  => '',
      },
    },
    no_index => {
      directory => [],
    }
  },
  MAKE => \$gnu_make,
  macro => {
    \$parallel_make ? (MAKEFLAGS => "-j\$jobs") : (),
    \$parallel_test ? ('override TEST_VERBOSE' => "scalar (eval chr(36) . q(ENV{HARNESS_OPTIONS}='j\$jobs'), 0)") : (),
    \$asan_on_linux ? ('override FULLPERL' => qq|LD_PRELOAD=\\\$\\\$(\$Config{cc} -print-file-name=libasan.so) ASAN_OPTIONS="log_path=\$asan_logs_dir/asan.log:exitcode=0" \$^X|) : (),
  },
  NORECURS => 1,
  CONFIGURE_REQUIRES => {
    \%configure_requires_and_prereq_pm,
  },
  PREREQ_PM => {
    \%configure_requires_and_prereq_pm,
  },
);

package MY {
  
  sub postamble {
    my \$make_rule = '';
    unless (\$no_build_spvm_modules) {
      my \$options = {};
      \$options->{config_global_file} = \$config_global_file;
      \$options->{order_only_dependent_files} = ['pm_to_blib'];
      
      \$options->{native_classes} = [
        $native_class_literal
      ];
      
      \$options->{precompile_classes} = [
        $precompile_class_literal
      ];
      
      my \$test_class_search_dir = 't/lib';
      
      $make_rule_parallel
    }
    return \$make_rule;
  }
}

sub generate_config_global_file {
  my (\$config_global_file, \$options) = \@_;
  
  my \$cc             = \$options->{cc};
  my \$ccflags        = \$options->{ccflags} // [];
  my \$defines        = \$options->{defines} // [];
  my \$include_dirs = \$options->{include_dirs};
  my \$ld             = \$options->{ld};
  my \$ldflags        = \$options->{ldflags} // [];
  my \$libs = \$options->{libs};
  my \$lib_dirs = \$options->{lib_dirs};
  my \$build_type     = \$options->{build_type};
  my \$debug          = \$options->{debug};
  my \$asan_on_linux = \$options->{asan_on_linux};
  my \$msvc = \$options->{msvc};
  
  if (\$debug) {
    \$build_type = 'Debug';
  }
  
  if (\$asan_on_linux) {
    push \@\$ccflags, "-fsanitize=address", "-fno-omit-frame-pointer";
    push \@\$ldflags, "-fsanitize=address";
  }
  
  my \$config_global_content = '';
  
  \$config_global_content .= <<"EOS";
my \\\$config_global = SPVM::Builder::Config::Global->new;
EOS
  
  if (\$msvc) {
    \$config_global_content .= <<"EOS";
use SPVM::Builder::Config::Global::MSVC;
\\\$config_global = SPVM::Builder::Config::Global::MSVC->new;
EOS
  }
  
  if (defined \$build_type) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_type('\$build_type');
EOS
  }
  
  if (defined \$cc) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'cc' => '\$cc'});
EOS
  }
  
  for my \$ccflag (\@\$ccflags) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'+ccflags' => ['\$ccflag']});
EOS
  }
  
  for my \$define (\@\$defines) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'+defines' => ['\$define']});
EOS
  }
  
  for my \$include_dir (\@\$include_dirs) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'+include_dirs' => ['\$include_dir']});
EOS
  }
  
  if (defined \$ld) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'ld' => '\$ld'});
EOS
  }
  
  for my \$ldflag (\@\$ldflags) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'+ldflags' => ['\$ldflag']});
EOS
  }
  
  for my \$lib (\@\$libs) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'+libs' => ['\$lib']});
EOS
  }
  
  for my \$lib_dir (\@\$lib_dirs) {
    \$config_global_content .= <<"EOS";
\\\$config_global->build_rule_any({'+lib_dirs' => ['\$lib_dir']});
EOS
  }
  
  \$config_global_content .= <<"EOS";
\\\$config_global;
EOS
  
  open my \$fh, '>', \$config_global_file or die "Can't open file '\$config_global_file': \$!";
  print \$fh \$config_global_content;
}

1;

=head1 Name 

SPVM::$class_name Makefile.PL

=head1 Description

Makefile.PL for L<SPVM::$class_name> build.

=head1 Command Line Options

See the following URL for the command line options:

L<https://github.com/yuki-kimoto/SPVM/blob/master/Makefile.PL>

=cut
END_OF_STRING

  # Generate file
  my $makefile_pl_rel_file = 'Makefile.PL';
  $self->generate_file($makefile_pl_rel_file, $makefile_pl_content);
}

sub generate_basic_test_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  my $spvm_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file($class_name, 'spvm');
  $spvm_class_rel_file =  $self->create_lib_rel_file($spvm_class_rel_file);
  
  # Content
  my $basic_test_content = <<"EOS";
use Test::More;

use strict;
use warnings;
use FindBin;
use lib "\$FindBin::Bin/lib";

use SPVM 'TestCase::$class_name';

use SPVM '$class_name';
use SPVM::$class_name;

my \$api = SPVM::api();

my \$start_memory_blocks_count = \$api->get_memory_blocks_count;

ok(SPVM::TestCase::$class_name->test);

# Version check
is(\$SPVM::${class_name}::VERSION, \$api->get_version_string("$class_name"));

\$api->destroy_runtime_permanent_vars;

my \$end_memory_blocks_count = \$api->get_memory_blocks_count;
is(\$end_memory_blocks_count, \$start_memory_blocks_count);

done_testing;
EOS
  
  # Generate file
  my $basic_test_rel_file = 't/basic.t';
  $self->generate_file($basic_test_rel_file, $basic_test_content);
}

sub generate_license_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # User name
  my $user_name = $self->user_name;
  unless (defined $user_name) {
    $user_name = '[--user-name]'
  }
  
  # Year
  my $year = $self->_year;
  
  # Content
  my $license_content = <<"EOS";
MIT License

Copyright (c) $year $user_name

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOS
  
  # Generate file
  my $license_rel_file = 'LICENSE';
  $self->generate_file($license_rel_file, $license_content);
}

sub generate_basic_test_spvm_class_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # Resource
  my $resource = $self->resource;
  
  # Content
  my $basic_test_spvm_class_content;
  
  if ($resource) {
    $basic_test_spvm_class_content = <<"EOS";
class TestCase::$class_name {
  use $class_name;
  native static method test : int ();
}
EOS
  }
  else {
    $basic_test_spvm_class_content = <<"EOS";
class TestCase::$class_name {
  use $class_name;
  static method test : int () {
    
    return 1;
  }
}
EOS
  }
  
  # Generate file
  my $basic_test_spvm_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file("TestCase::$class_name", 'spvm');
  $basic_test_spvm_class_rel_file = "t/lib/$basic_test_spvm_class_rel_file";
  $self->generate_file($basic_test_spvm_class_rel_file, $basic_test_spvm_class_content);
}

sub generate_basic_test_native_config_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # Resource
  my $resource = $self->resource;

  # C or C++
  my $native = $self->native;
  my $new_method;
  if ($native eq 'c') {
    $new_method = 'new_c99';
  }
  elsif ($native eq 'c++') {
    $new_method = 'new_cpp';
  }
  
  # Content
  my $basic_test_native_config_content = <<"EOS";
my \$config = SPVM::Builder::Config->$new_method;

\$config->use_resource('$class_name');

\$config;
EOS
  
  # Generate file
  my $config_ext = SPVM::Builder::Config::Util::get_config_ext();
  my $basic_test_native_config_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file("TestCase::$class_name", $config_ext);
  $basic_test_native_config_rel_file = "t/lib/$basic_test_native_config_rel_file";
  $self->generate_file($basic_test_native_config_rel_file, $basic_test_native_config_content);
}

sub generate_basic_test_native_class_file {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  # Resource
  my $resource = $self->resource;

  # extern C for C++
  my $native = $self->native;
  my $extern_c_start;
  my $extern_c_end;
  if ($native eq 'c++') {
    $extern_c_start = qq(extern "C" {);
    $extern_c_end = "}";
  }
  else {
    $extern_c_start = '';
    $extern_c_end = '';
  }
  
  # Content
  my $native_class_name = $class_name;
  $native_class_name =~ s/::/__/g;
  my $basic_test_native_class_content = <<"EOS";
#include "spvm_native.h"

$extern_c_start

int32_t SPVM__TestCase__${native_class_name}__test(SPVM_ENV* env, SPVM_VALUE* stack) {
  
  stack[0].ival = 1;
  
  return 0;
}

$extern_c_end
EOS
  
  # Generate file
  my $native_module_ext;
  if (defined $native) {
    if ($native eq 'c') {
      $native_module_ext = 'c';
    }
    elsif ($native eq 'c++') {
      $native_module_ext = 'cpp';
    }
  }
  my $basic_test_native_class_rel_file = SPVM::Builder::Util::convert_class_name_to_rel_file("TestCase::$class_name", $native_module_ext);
  $basic_test_native_class_rel_file = "t/lib/$basic_test_native_class_rel_file";
  $self->generate_file($basic_test_native_class_rel_file, $basic_test_native_class_content);
}

sub generate_dist {
  my ($self) = @_;
  
  my $class_name = $self->class_name;
  
  unless (length $class_name) {
    confess("A class name must be specified");
  }
  
  if ($class_name =~ /-/) {
    confess("The class name \"$class_name\" cannnot contain \"-\"");
  }
  
  my $native = $self->native;
  my $interface = $self->interface;
  my $resource = $self->resource;
  
  if ($interface && $resource) {
    die "--interface option and --resource option cannot be specified at the same time"
  }
  
  my $class_name_rel_file = $class_name;
  $class_name_rel_file =~ s|::|/|g;
  
  # Generate output directory
  my $output_dir = $self->output_dir;
  $self->generate_dir($output_dir);
  
  # Generate SPVM class file
  $self->generate_spvm_class_file;
  
  # Generate Perl class file
  my $no_pm_file = $self->no_pm_file;
  unless ($no_pm_file) {
    $self->generate_perl_class_file;
  }
  
  if ($native) {
    # Generate native config file
    $self->generate_native_config_file;
    
    # Generate native class file
    unless ($resource) {
      $self->generate_native_class_file;
    }
    
    # Generate ".gitkeep" file for native class include directory
    $self->generate_gitkeep_file_for_native_module_include_dir;
    
    # Generate ".gitkeep" file for native class src directory
    $self->generate_gitkeep_file_for_native_module_src_dir;
  }
  
  my $only_lib_files = $self->only_lib_files;
  unless ($only_lib_files) {
    
    # Generate .gitignore file
    $self->generate_gitignore_file;
    
    # Generate .gitattributes file
    $self->generate_gitattributes_file;
    
    # Generate MANIFEST.SKIP file
    $self->generate_manifest_skip_file;
    
    # Generate Changes file
    $self->generate_changes_file;
    
    # Generate README.md file
    $self->generate_readme_markdown_file;
    
    # Generate Makefile.PL file
    $self->generate_makefile_pl_file;
    
    # Generate basic test file
    $self->generate_basic_test_file;

    # Generate basic test SPVM class file
    $self->generate_basic_test_spvm_class_file;

    # Generate license file
    $self->generate_license_file;
    
    if ($resource) {
      # Generate basic test native class file
      $self->generate_basic_test_native_class_file;

      # Generate basic test native config file
      $self->generate_basic_test_native_config_file;
    }
  }
}

sub _year {
  my ($self) = @_;
  
  # Year
  my $today_tp = Time::Piece::localtime;
  my $year = $today_tp->year;
  
  return $year;
}

1;

=head1 Name

SPVM::Dist - Generating SPVM Distrubution

=head2 Description

SPVM::Dist class has methods to generate an SPVM Distrubution.

=head2 Usage

  my $dist = SPVM::Dist->new(
    class_name => 'Math',
  );
  
  $dist->generate_dist;

=head1 Copyright & License

Copyright (c) 2023 Yuki Kimoto

MIT License
