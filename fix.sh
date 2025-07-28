sudo curl -fsSL https://repo.cloudpanel.io/key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/cloudpanel.gpg
sudo echo "deb [signed-by=/usr/share/keyrings/cloudpanel.gpg] https://d17k9fuiwb52nc.cloudfront.net noble main" | sudo tee /etc/apt/sources.list.d/cloudpanel.list
sudo apt update
