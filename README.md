# DevOps HW1 — Bash script

## Задание

Задание по bash:

Написать bash скрипт который:
- Создает группу dev в которую добавляются все "не системные" пользователи.
- Группе dev выдаются права на sudo без запроса пароля.
- Для всех пользователей создает директории по маске <user_name>_workdir
- Путь до создаваемых директорий должен задаваться через ключ -d, если ключ не задан, то параметр должен быть запрошен при запуске скрипта
- Создаваемые директории должны быть с правами 660, владелец - пользователь, группа - группа пользователя.
- Для всех созданных директорий должен быть прописан в доступ "чтение" для группы dev.
- Весь лог должен писаться и в stdout и в файл.

## Выполнение и проверка результата:
```
ubuntu@ubuntu:~/devops/martynov-devops-hw1$ sudo ./setup_dev_group.sh -d /opt/workdirs
========================================
DevOps HW1 Bash script started
Log file: ./setup_dev_group.log
Workdir base path: /opt/workdirs
========================================

Creating group dev if it does not exist...
Group dev created

Configuring sudo without password for dev group...
/tmp/tmp.KDhLMKOWOT: parsed OK
Sudoers file created: /etc/sudoers.d/dev-nopasswd

Creating base directory if it does not exist...
Base directory is ready: /opt/workdirs

Searching non-system users...
Found users:
 - ubuntu
 - installer

Processing users...

----------------------------------------
Processing user: ubuntu
Primary group: ubuntu
Adding user ubuntu to dev group...
Creating directory: /opt/workdirs/ubuntu_workdir
Setting owner: ubuntu:ubuntu
Setting permissions: 660
Adding read ACL for dev group...
Result:
drw-rw----+ 2 ubuntu ubuntu 40 May 11 18:25 /opt/workdirs/ubuntu_workdir
getfacl: Removing leading '/' from absolute path names
# file: opt/workdirs/ubuntu_workdir
# owner: ubuntu
# group: ubuntu
user::rw-
group::rw-
group:dev:r--
mask::rw-
other::---


----------------------------------------
Processing user: installer
Primary group: installer
Adding user installer to dev group...
Creating directory: /opt/workdirs/installer_workdir
Setting owner: installer:installer
Setting permissions: 660
Adding read ACL for dev group...
Result:
drw-rw----+ 2 installer installer 40 May 11 18:25 /opt/workdirs/installer_workdir
getfacl: Removing leading '/' from absolute path names
# file: opt/workdirs/installer_workdir
# owner: installer
# group: installer
user::rw-
group::rw-
group:dev:r--
mask::rw-
other::---

ubuntu@ubuntu:~/devops/martynov-devops-hw1$ getent group dev
dev:x:1002:ubuntu,installer
ubuntu@ubuntu:~/devops/martynov-devops-hw1$ sudo cat /etc/sudoers.d/dev-nopasswd
%dev ALL=(ALL:ALL) NOPASSWD:ALL
ubuntu@ubuntu:~/devops/martynov-devops-hw1$ ls -la /opt/workdirs
total 0
drwxr-xr-x  4 root      root      80 May 11 18:25 .
drwxr-xr-x  1 root      root      60 May 11 18:25 ..
drw-rw----+ 2 installer installer 40 May 11 18:25 installer_workdir
drw-rw----+ 2 ubuntu    ubuntu    40 May 11 18:25 ubuntu_workdir
ubuntu@ubuntu:~/devops/martynov-devops-hw1$ getfacl /opt/workdirs/installer_workdir
getfacl: Removing leading '/' from absolute path names
# file: opt/workdirs/installer_workdir
# owner: installer
# group: installer
user::rw-
group::rw-
group:dev:r--
mask::rw-
other::---

ubuntu@ubuntu:~/devops/martynov-devops-hw1$ cat setup_dev_group.log
========================================
DevOps HW1 Bash script started
Log file: ./setup_dev_group.log
Workdir base path: /opt/workdirs
========================================

Creating group dev if it does not exist...
Group dev created

Configuring sudo without password for dev group...
/tmp/tmp.KDhLMKOWOT: parsed OK
Sudoers file created: /etc/sudoers.d/dev-nopasswd

Creating base directory if it does not exist...
Base directory is ready: /opt/workdirs

Searching non-system users...
Found users:
 - ubuntu
 - installer

Processing users...

----------------------------------------
Processing user: ubuntu
Primary group: ubuntu
Adding user ubuntu to dev group...
Creating directory: /opt/workdirs/ubuntu_workdir
Setting owner: ubuntu:ubuntu
Setting permissions: 660
Adding read ACL for dev group...
Result:
drw-rw----+ 2 ubuntu ubuntu 40 May 11 18:25 /opt/workdirs/ubuntu_workdir
getfacl: Removing leading '/' from absolute path names
# file: opt/workdirs/ubuntu_workdir
# owner: ubuntu
# group: ubuntu
user::rw-
group::rw-
group:dev:r--
mask::rw-
other::---


----------------------------------------
Processing user: installer
Primary group: installer
Adding user installer to dev group...
Creating directory: /opt/workdirs/installer_workdir
Setting owner: installer:installer
Setting permissions: 660
Adding read ACL for dev group...
Result:
drw-rw----+ 2 installer installer 40 May 11 18:25 /opt/workdirs/installer_workdir
getfacl: Removing leading '/' from absolute path names
# file: opt/workdirs/installer_workdir
# owner: installer
# group: installer
user::rw-
group::rw-
group:dev:r--
mask::rw-
other::---


========================================
Script completed successfully
========================================
```
