use serde::Deserialize;

#[derive(Debug, Deserialize)]
pub struct CreateSupportTicket {
    pub category: String,
    pub subject: String,
    pub message: String,
    pub name: String,
    #[serde(rename = "contact_mobile")]
    pub contact_mobile: String,
}
